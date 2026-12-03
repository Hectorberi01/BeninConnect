using BeninConnect.Modules.Identity.Application;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Infrastructure;

/// <summary>Section « Identity:Cleanup ».</summary>
public sealed class AccountCleanupSettings
{
    public const string Section = "Identity:Cleanup";

    /// <summary>Compte jamais vérifié supprimé après ce délai (0 : jamais).</summary>
    public int UnverifiedAccountDays { get; set; } = 30;
}

/// <summary>
/// Comptes : codes de réinitialisation expirés effacés, comptes jamais vérifiés supprimés après UnverifiedAccountDays
/// (même chemin que la suppression par le membre : MemberDeleted).
/// </summary>
public sealed class AccountsCleanupTask(IIdentityDb db, AccountCleanupSettings settings, TimeProvider clock, AccountRemoval accountRemoval) : IScheduledTask
{
    private const int Batch = 100;

    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var codes = await db.Users.Where(u => u.PasswordResetExpiresAt != null && u.PasswordResetExpiresAt < now)
            .ExecuteUpdateAsync(s => s
                .SetProperty(u => u.PasswordResetCode, (string?)null)
                .SetProperty(u => u.PasswordResetExpiresAt, (DateTimeOffset?)null)
                .SetProperty(u => u.PasswordResetAttempts, 0), ct);

        var removed = 0;
        if (settings.UnverifiedAccountDays > 0)
        {
            var limit = now.AddDays(-settings.UnverifiedAccountDays);
            var stale = await db.Users.Where(u => !u.IsEmailVerified && u.JoinedAt < limit).OrderBy(u => u.JoinedAt).Take(Batch).ToListAsync(ct);
            foreach (var user in stale)
            {
                await accountRemoval.RemoveAsync(user, ct);
                removed++;
            }
        }

        return $"{codes} code(s) de réinitialisation expiré(s) effacé(s), {removed} compte(s) non vérifié(s) supprimé(s).";
    }
}

/// <summary>Section « Identity:OrphanData ».</summary>
public sealed class OrphanMemberDataSettings
{
    public const string Section = "Identity:OrphanData";

    /// <summary>false : rapport seulement, rien n'est effacé.</summary>
    public bool Purge { get; set; } = true;

    public int MaxPerRun { get; set; } = 100;

    /// <summary>Au-delà, rien n'est effacé : anomalie à vérifier (mauvaise base, table vidée…).</summary>
    public int AbortAbove { get; set; } = 500;
}

/// <summary>
/// Filet de la suppression de compte : MemberDeleted republié pour chaque membre absent d'Identity
/// mais encore présent dans un module (abonné en échec, API arrêtée pendant la suppression).
/// </summary>
public sealed class OrphanMemberDataTask(
    IIdentityDb db, IEnumerable<IMemberReferences> sources, IServiceScopeFactory scopes, OrphanMemberDataSettings settings,
    ILogger<OrphanMemberDataTask> log) : IScheduledTask
{
    private const int LookupSize = 1000;

    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var referenced = new HashSet<Guid>();
        foreach (var source in sources)
        {
            referenced.UnionWith(await source.MemberIdsAsync(ct));
        }

        referenced.Remove(Guid.Empty);

        // Identity lu après les modules : un compte créé entre-temps n'est pas pris pour un orphelin
        if (!await db.Users.AnyAsync(ct))
        {
            throw new InfrastructureException("Aucun membre dans Identity : vérification annulée.");
        }

        var existing = new HashSet<Guid>();
        foreach (var chunk in referenced.Chunk(LookupSize))
        {
            var ids = chunk.ToList();
            existing.UnionWith(await db.Users.AsNoTracking().Where(u => ids.Contains(u.Id)).Select(u => u.Id).ToListAsync(ct));
        }

        var orphans = referenced.Except(existing).ToList();
        if (orphans.Count == 0)
        {
            return "Aucune donnée orpheline.";
        }

        if (orphans.Count > settings.AbortAbove)
        {
            throw new InfrastructureException(
                $"{orphans.Count} membres absents d'Identity : rien n'est effacé au-delà de {settings.AbortAbove} (Identity:OrphanData:AbortAbove).");
        }

        if (!settings.Purge)
        {
            return $"{orphans.Count} membre(s) supprimé(s) avec des données restantes (rapport seulement : Identity__OrphanData__Purge=true pour effacer).";
        }

        var batch = orphans.Take(Math.Max(1, settings.MaxPerRun)).ToList();
        foreach (var id in batch)
        {
            // Un scope par membre : un abonné en échec ne bloque pas les suivants
            await using var scope = scopes.CreateAsyncScope();
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new MemberDeleted(id), ct);
        }

        log.LogWarning("Données de {Count} membre(s) supprimé(s) effacées par la réconciliation", batch.Count);
        var rest = orphans.Count - batch.Count;
        return $"{batch.Count} membre(s) supprimé(s) : données restantes effacées{(rest > 0 ? $", {rest} au prochain passage" : "")}.";
    }
}

/// <summary>Photos de profil et de couverture.</summary>
public sealed class IdentityMediaReferences(IIdentityDb db) : IMediaReferences
{
    public async Task<IReadOnlyCollection<string>> ImagePathsAsync(CancellationToken ct)
    {
        var rows = await db.Users.AsNoTracking().Where(u => u.AvatarImage != null || u.CoverImage != null)
            .Select(u => new { u.AvatarImage, u.CoverImage }).ToListAsync(ct);
        return rows.SelectMany(r => new[] { r.AvatarImage, r.CoverImage }).OfType<string>().ToList();
    }
}
