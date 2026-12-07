using BeninConnect.Modules.Identity.Application;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Identity.Infrastructure.Tasks;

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
