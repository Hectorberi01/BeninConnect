using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;

namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Configuration des sources : création au besoin, secrets, sources dues ou activées, fenêtre d'import.</summary>
public sealed class JobSourceConfigs(IJobsDb db, ISecretProtector protector, JobsOptions options, TimeProvider clock)
{
    /// <summary>Crée les configurations manquantes (désactivées) et la ligne de réglages.</summary>
    public async Task EnsureConfigAsync(CancellationToken ct)
    {
        var existing = await db.Sources.Select(s => s.Source).ToListAsync(ct);
        foreach (var source in Enum.GetValues<JobSource>().Except(existing))
        {
            db.Sources.Add(JobSourceConfig.CreateDefault(source));
        }

        if (!await db.Settings.AnyAsync(ct))
        {
            db.Settings.Add(JobSettings.CreateDefault());
        }

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException)
        {
            // Créées en même temps par une autre requête
            db.ClearTracking();
        }
    }

    public JobSourceContext ContextFor(JobSourceConfig config)
    {
        var secret = options.EnvironmentSecret(config.Source)
                     ?? (config.EncryptedSecret is { } e ? protector.Unprotect(e) : null);
        return new JobSourceContext(config.ClientId, secret);
    }

    /// <summary>Sources activées dont l'intervalle est écoulé.</summary>
    public async Task<IReadOnlyList<JobSource>> DueSourcesAsync(CancellationToken ct)
    {
        await EnsureConfigAsync(ct);
        var now = clock.GetUtcNow();
        var all = await db.Sources.AsNoTracking().ToListAsync(ct);
        return all.Where(s => s.IsDue(now)).Select(s => s.Source).Order().ToList();
    }

    /// <summary>Sources activées, intervalle écoulé ou non (lancement manuel).</summary>
    public async Task<IReadOnlyList<JobSource>> EnabledSourcesAsync(CancellationToken ct)
    {
        await EnsureConfigAsync(ct);
        return (await db.Sources.AsNoTracking().Where(s => s.IsEnabled).Select(s => s.Source).ToListAsync(ct)).Order().ToList();
    }

    /// <summary>Configuration suivie d'une source (créée au besoin).</summary>
    public async Task<JobSourceConfig> ConfigAsync(JobSource source, CancellationToken ct)
    {
        await EnsureConfigAsync(ct);
        return await db.Sources.FirstAsync(s => s.Source == source, ct);
    }

    /// <summary>Jours d'offres à lire : plus large au premier import.</summary>
    public int SinceDays(JobSourceConfig config) => config.LastSuccessAt is null ? options.FirstImportDays : options.NextImportDays;
}
