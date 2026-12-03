using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Jobs.Application;

public enum SecretState
{
    None,
    Console,
    Environment,
    Unreadable
}

public sealed record JobSourceDto(
    JobSource Source, string Label, bool IsEnabled, int ImportIntervalMinutes, int MinIntervalMinutes, string? ClientId, bool NeedsClientId,
    bool NeedsSecret, SecretState SecretState, DateTimeOffset? SecretUpdatedAt, IReadOnlyList<JobSearchDefinition> Searches,
    DateTimeOffset? LastRunAt, DateTimeOffset? LastSuccessAt, string? LastError, int LastAdded, int LastUpdated, int LastDuplicates,
    int LastHidden, int LastExpired, int ActiveOffers);

public sealed record JobsAdminOverviewDto(
    bool WorkerEnabled, IReadOnlyList<JobSourceDto> Sources, IReadOnlyList<string> AlertKeywords, int ReportThreshold, IReadOnlyList<LabelCount> Counts);

public sealed record JobReportDto(string Reason, DateTimeOffset CreatedAt, bool Handled);

public sealed record AdminJobOfferDto(
    Guid Id, string Title, string? CompanyName, string LocationLabel, string Country, JobSource Source, string SourceLabel, JobOfferStatus Status,
    HiddenReason HiddenReason, bool NeedsReview, string? AlertKeyword, int ReportCount, bool IsDuplicate, DateTimeOffset PublishedAt,
    DateTimeOffset ImportedAt, string ApplyUrl, string Excerpt, IReadOnlyList<JobReportDto> Reports,
    string ExternalId, string SearchKey, ContractType ContractType, string? ContractLabel, bool IsRemote, string? Department,
    DateTimeOffset LastSeenAt, DateTimeOffset? ClosingAt, DateTimeOffset? ExpiredAt, int Favorites);

/// <summary>Offre complète pour la console (description entière, offre d'origine si doublon).</summary>
public sealed record AdminJobOfferDetailDto(
    AdminJobOfferDto Offer, string Description, string? WorkingTime, string? SalaryLabel, string? SectorLabel, string? CompanyLogoUrl,
    Guid? DuplicateOfId, string? DuplicateOfTitle, string? DuplicateOfSource);

public enum AdminOfferView
{
    Review,
    Hidden,
    Reported,
    All,
    Visible,
    Expired,
    Duplicates
}

public sealed record GetJobsAdminOverviewQuery : IQuery<JobsAdminOverviewDto>;

public sealed record UpdateJobSourceCommand(JobSource Source, bool IsEnabled, int ImportIntervalMinutes, string? ClientId, IReadOnlyList<JobSearchDefinition>? Searches)
    : ICommand<JobSourceDto>;

/// <summary>Secret vide : supprimé.</summary>
public sealed record SetJobSourceSecretCommand(JobSource Source, string? Secret) : ICommand<JobSourceDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        (Secret?.Length ?? 0) > 500 ? [(nameof(Secret), "Secret trop long.")] : [];
}

public sealed record RunJobImportCommand(JobSource Source) : ICommand<ImportReport>;

public sealed record UpdateJobSettingsCommand(IReadOnlyList<string> AlertKeywords, int ReportThreshold) : ICommand<JobsAdminOverviewDto>;

public sealed record GetAdminJobOffersQuery(AdminOfferView View, string? Q, JobSource? Source, int Skip = 0, int Take = 25)
    : IQuery<PagedResult<AdminJobOfferDto>>;

public sealed record GetAdminJobOfferQuery(Guid Id) : IQuery<AdminJobOfferDetailDto>;

/// <summary>Aperçu de la console : exactement la liste et la fiche des membres (sans favoris).</summary>
public sealed record PreviewJobsQuery(JobSearchQuery Search) : IQuery<JobPageDto>;

public sealed record PreviewJobQuery(Guid Id) : IQuery<JobOfferDto>;

public sealed record PreviewJobFiltersQuery : IQuery<JobFiltersDto>;

public sealed record ShowJobOfferCommand(Guid Id) : ICommand<AdminJobOfferDto>;

public sealed record HideJobOfferCommand(Guid Id) : ICommand<AdminJobOfferDto>;

public sealed class GetJobsAdminOverviewHandler(JobsAdminOverview overview) : IRequestHandler<GetJobsAdminOverviewQuery, JobsAdminOverviewDto>
{
    public Task<JobsAdminOverviewDto> Handle(GetJobsAdminOverviewQuery request, CancellationToken ct) => overview.ReadAsync(ct);
}

/// <summary>Vue d'ensemble de la console : sources, réglages, compteurs d'offres.</summary>
public sealed class JobsAdminOverview(IJobsDb db, JobSourceConfigs sourceConfigs, JobsOptions options, AdminJobSourceViews sourceViews)
{
    public async Task<JobsAdminOverviewDto> ReadAsync(CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        // Ordre de priorité des sources (la colonne est du texte : tri en mémoire)
        var sources = (await db.Sources.AsNoTracking().ToListAsync(ct)).OrderBy(s => s.Source).ToList();
        var active = await sourceViews.ActiveCountsAsync(ct);
        var settings = await db.Settings.AsNoTracking().FirstAsync(ct);
        var counts = new List<LabelCount>
        {
            new("Actives", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null, ct)),
            new("À revoir", await db.Offers.CountAsync(o => o.NeedsReview, ct)),
            new("Masquées", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Hidden, ct)),
            new("Doublons", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId != null, ct)),
            new("Expirées", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Expired, ct))
        };
        return new JobsAdminOverviewDto(options.WorkerEnabled, sources.Select(s => sourceViews.ToDto(s, active)).ToList(), settings.AlertKeywords,
            settings.ReportThreshold, counts);
    }
}

public sealed class UpdateJobSourceHandler(IJobsDb db, JobSourceConfigs sourceConfigs, IAdminSession admin, AdminJobSourceViews sourceViews) : IRequestHandler<UpdateJobSourceCommand, JobSourceDto>
{
    public async Task<JobSourceDto> Handle(UpdateJobSourceCommand request, CancellationToken ct)
    {
        var config = await sourceConfigs.ConfigAsync(request.Source, ct);
        config.Configure(request.IsEnabled, request.ImportIntervalMinutes, request.ClientId, request.Searches ?? []);
        if (config.IsEnabled && JobSourceConfig.NeedsSecret(config.Source) && sourceConfigs.ContextFor(config).Secret is null)
        {
            throw new DomainException("Enregistrez d'abord le secret de cette source.");
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Source d'offres d'emploi modifiée", "JobSource", null,
            $"{JobSources.Label(config.Source)} — {(config.IsEnabled ? "active" : "désactivée")}, toutes les {config.ImportIntervalMinutes} min, {config.Searches.Count} recherche(s)", ct);
        return sourceViews.ToDto(config, await sourceViews.ActiveCountsAsync(ct));
    }
}

public sealed class SetJobSourceSecretHandler(IJobsDb db, ISecretProtector protector, IAdminSession admin, TimeProvider clock, JobSourceConfigs sourceConfigs, AdminJobSourceViews sourceViews) : IRequestHandler<SetJobSourceSecretCommand, JobSourceDto>
{
    public async Task<JobSourceDto> Handle(SetJobSourceSecretCommand request, CancellationToken ct)
    {
        var config = await sourceConfigs.ConfigAsync(request.Source, ct);
        if (!JobSourceConfig.NeedsSecret(config.Source))
        {
            throw new DomainException("Cette source n'utilise pas de secret.");
        }

        var secret = string.IsNullOrWhiteSpace(request.Secret) ? null : request.Secret.Trim();
        config.SetSecret(secret is null ? null : protector.Protect(secret), clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(secret is null ? "Secret d'une source d'emploi supprimé" : "Secret d'une source d'emploi enregistré", "JobSource", null,
            JobSources.Label(config.Source), ct);
        return sourceViews.ToDto(config, await sourceViews.ActiveCountsAsync(ct));
    }
}

/// <summary>Import lancé depuis la console, même si la source est désactivée (test de la configuration).</summary>
public sealed class RunJobImportHandler(IJobsDb db, JobSourceConfigs sourceConfigs, JobImporter importer, IAdminSession admin) : IRequestHandler<RunJobImportCommand, ImportReport>
{
    public async Task<ImportReport> Handle(RunJobImportCommand request, CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        var config = await db.Sources.AsNoTracking().FirstAsync(s => s.Source == request.Source, ct);
        if (request.Source == JobSource.Remotive)
        {
            throw new DomainException("Remotive : import impossible tant que BéninConnect exige un compte (CGU Remotive).");
        }

        if (JobSourceConfig.NeedsClientId(config.Source) && config.ClientId is null)
        {
            throw new DomainException("Renseignez d'abord l'identifiant de la source.");
        }

        if (config.Searches.Count == 0)
        {
            throw new DomainException("Ajoutez au moins une recherche.");
        }

        var report = await importer.RunAsync(request.Source, ct);
        await admin.LogAsync("Import d'offres d'emploi lancé", "JobSource", null,
            $"{JobSources.Label(request.Source)} — {report.Added} ajoutée(s), {report.Updated} mise(s) à jour, {report.Errors.Count} erreur(s)", ct);
        return report;
    }
}

public sealed class UpdateJobSettingsHandler(IJobsDb db, JobSourceConfigs sourceConfigs, IAdminSession admin, JobsAdminOverview overview) : IRequestHandler<UpdateJobSettingsCommand, JobsAdminOverviewDto>
{
    public async Task<JobsAdminOverviewDto> Handle(UpdateJobSettingsCommand request, CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        var settings = await db.Settings.FirstAsync(ct);
        settings.Update(request.AlertKeywords, request.ReportThreshold);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Réglages des offres d'emploi modifiés", "JobSettings", null,
            $"{settings.AlertKeywords.Count} mot(s)-clé(s) d'alerte, masquage à {settings.ReportThreshold} signalement(s)", ct);
        return await overview.ReadAsync(ct);
    }
}

public sealed class GetAdminJobOffersHandler(IJobsDb db, AdminJobOfferViews offerViews) : IRequestHandler<GetAdminJobOffersQuery, PagedResult<AdminJobOfferDto>>
{
    public async Task<PagedResult<AdminJobOfferDto>> Handle(GetAdminJobOffersQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Offers.AsNoTracking();
        query = request.View switch
        {
            AdminOfferView.Review => query.Where(o => o.NeedsReview),
            AdminOfferView.Hidden => query.Where(o => o.Status == JobOfferStatus.Hidden),
            AdminOfferView.Reported => query.Where(o => o.ReportCount > 0),
            AdminOfferView.Visible => query.Where(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null),
            AdminOfferView.Expired => query.Where(o => o.Status == JobOfferStatus.Expired),
            AdminOfferView.Duplicates => query.Where(o => o.DuplicateOfId != null),
            _ => query
        };
        if (Text.Like(request.Q) is { } q)
        {
            var pattern = $"%{q.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_")}%";
            query = query.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.CompanyName ?? "", pattern, "\\"));
        }

        if (request.Source is { } source)
        {
            query = query.Where(o => o.Source == source);
        }

        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(o => o.ImportedAt).ThenByDescending(o => o.Number).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminJobOfferDto>(await offerViews.DescribeAsync(page, ct), total, skip);
    }
}

public sealed class GetAdminJobOfferHandler(IJobsDb db, AdminJobOfferViews offerViews) : IRequestHandler<GetAdminJobOfferQuery, AdminJobOfferDetailDto>
{
    public async Task<AdminJobOfferDetailDto> Handle(GetAdminJobOfferQuery request, CancellationToken ct)
    {
        var offer = await db.Offers.AsNoTracking().FirstOrDefaultAsync(o => o.Id == request.Id, ct) ?? throw new NotFoundException("Offre");
        var original = offer.DuplicateOfId is { } id ? await db.Offers.AsNoTracking().FirstOrDefaultAsync(o => o.Id == id, ct) : null;
        return new AdminJobOfferDetailDto((await offerViews.DescribeAsync([offer], ct))[0], offer.Description, offer.WorkingTime, offer.SalaryLabel,
            offer.SectorLabel, offer.CompanyLogoUrl, offer.DuplicateOfId, original?.Title, original?.SourceLabel);
    }
}

public sealed class PreviewJobsHandler(IJobsDb db) : IRequestHandler<PreviewJobsQuery, JobPageDto>
{
    public async Task<JobPageDto> Handle(PreviewJobsQuery request, CancellationToken ct)
    {
        var (items, next) = await JobQueries.SearchAsync(JobQueries.Visible(db.Offers), request.Search, ct);
        return new JobPageDto(items.Select(o => MemberJobSupport.Summary(o, false)).ToList(), next);
    }
}

public sealed class PreviewJobHandler(IJobsDb db) : IRequestHandler<PreviewJobQuery, JobOfferDto>
{
    public async Task<JobOfferDto> Handle(PreviewJobQuery request, CancellationToken ct) =>
        JobQueries.Detail(await JobQueries.FindReadableAsync(db.Offers, request.Id, ct), false, false);
}

public sealed class PreviewJobFiltersHandler(IJobsDb db) : IRequestHandler<PreviewJobFiltersQuery, JobFiltersDto>
{
    public Task<JobFiltersDto> Handle(PreviewJobFiltersQuery request, CancellationToken ct) => JobQueries.FiltersAsync(JobQueries.Visible(db.Offers), ct);
}

public sealed class ShowJobOfferHandler(TimeProvider clock, JobOfferDecisions offerDecisions) : IRequestHandler<ShowJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(ShowJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Show(clock.GetUtcNow()), "Offre d'emploi réaffichée", ct);
}

public sealed class HideJobOfferHandler(JobOfferDecisions offerDecisions) : IRequestHandler<HideJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(HideJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Hide(HiddenReason.Admin), "Offre d'emploi masquée définitivement", ct);
}

/// <summary>Console : configuration des sources, réglages de modération, file des offres masquées ou signalées. Outils communs à ses handlers.</summary>
/// <summary>Décision de la console sur une offre (masquer, rétablir) : signalements traités, journal d'audit.</summary>
public sealed class JobOfferDecisions(IJobsDb db, IAdminSession admin, AdminJobOfferViews offerViews)
{
    public async Task<AdminJobOfferDto> DecideAsync(Guid id, Action<JobOffer> decide, string action, CancellationToken ct)
    {
        var offer = await db.Offers.FirstOrDefaultAsync(o => o.Id == id, ct) ?? throw new NotFoundException("Offre");
        decide(offer);
        foreach (var report in await db.Reports.Where(r => r.OfferId == id && !r.Handled).ToListAsync(ct))
        {
            report.MarkHandled();
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync(action, "JobOffer", offer.Id, $"{offer.Title} — {offer.SourceLabel}", ct);
        return (await offerViews.DescribeAsync([offer], ct))[0];
    }
}

/// <summary>Offres vues par la console : signalements et favoris.</summary>
public sealed class AdminJobOfferViews(IJobsDb db)
{
    public async Task<List<AdminJobOfferDto>> DescribeAsync(IReadOnlyList<JobOffer> offers, CancellationToken ct)
    {
        var ids = offers.Select(o => o.Id).ToList();
        var reports = (await db.Reports.AsNoTracking().Where(r => ids.Contains(r.OfferId)).OrderByDescending(r => r.CreatedAt).ToListAsync(ct))
            .ToLookup(r => r.OfferId);
        var favorites = await db.Favorites.AsNoTracking().Where(f => ids.Contains(f.OfferId)).GroupBy(f => f.OfferId)
            .Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        return offers.Select(o => new AdminJobOfferDto(
            o.Id, o.Title, o.CompanyName, o.LocationLabel, o.Country, o.Source, o.SourceLabel, o.Status, o.HiddenReason, o.NeedsReview,
            o.AlertKeyword, o.ReportCount, o.DuplicateOfId is not null, o.PublishedAt, o.ImportedAt, o.ApplyUrl, Text.Excerpt(o.Description, 400),
            reports[o.Id].Take(20).Select(r => new JobReportDto(r.Reason, r.CreatedAt, r.Handled)).ToList(),
            o.ExternalId, o.SearchKey, o.ContractType, o.ContractLabel, o.IsRemote, o.Department, o.LastSeenAt, o.ClosingAt, o.ExpiredAt,
            favorites.GetValueOrDefault(o.Id))).ToList();
    }
}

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
