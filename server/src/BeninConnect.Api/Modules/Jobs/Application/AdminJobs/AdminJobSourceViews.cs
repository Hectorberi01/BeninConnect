using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs;

/// <summary>Sources vues par la console : offres actives et état du secret.</summary>
public sealed class AdminJobSourceViews(IJobsDb db, ISecretProtector protector, JobsOptions options)
{
    public async Task<Dictionary<JobSource, int>> ActiveCountsAsync(CancellationToken ct) =>
        await db.Offers.Where(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null)
            .GroupBy(o => o.Source).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);

    public JobSourceDto ToDto(JobSourceConfig s, Dictionary<JobSource, int> active)
    {
        var state = options.EnvironmentSecret(s.Source) is not null
            ? SecretState.Environment
            : s.EncryptedSecret is null
                ? SecretState.None
                : protector.Unprotect(s.EncryptedSecret) is null ? SecretState.Unreadable : SecretState.Console;
        return new JobSourceDto(s.Source, JobSources.Label(s.Source), s.IsEnabled, s.ImportIntervalMinutes, JobSources.MinIntervalMinutes(s.Source),
            s.ClientId, JobSourceConfig.NeedsClientId(s.Source), JobSourceConfig.NeedsSecret(s.Source), state, s.SecretUpdatedAt, s.Searches,
            s.LastRunAt, s.LastSuccessAt, s.LastError, s.LastAdded, s.LastUpdated, s.LastDuplicates, s.LastHidden, s.LastExpired,
            active.GetValueOrDefault(s.Source));
    }
}
