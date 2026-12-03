using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Vues de la console des services (prestataires, offres, avis, signalements, justificatifs) : lecture seule.</summary>
public sealed class AdminServicesReader(IServicesDb db, IMemberDirectory memberDirectory)
{
    public async Task<List<AdminProviderDto>> ProvidersAsync(IReadOnlyList<ProviderProfile> providers, CancellationToken ct)
    {
        var ids = providers.Select(p => p.Id).ToList();
        var offerings = await db.Offerings.AsNoTracking().Where(o => ids.Contains(o.ProviderId)).GroupBy(o => o.ProviderId)
            .Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        var documents = await db.Documents.AsNoTracking().Where(d => ids.Contains(d.ProviderId) && d.Status == DocumentStatus.Pending).GroupBy(d => d.ProviderId)
            .Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        var names = await memberDirectory.GetNamesAsync(providers.Select(p => p.UserId).Distinct(), ct);
        return providers.Select(p => new AdminProviderDto(p.Id, p.UserId, names.GetValueOrDefault(p.UserId) ?? "Membre supprimé", p.DisplayName, p.PhotoPath,
            p.City, p.Country, p.Status, p.HiddenReason, p.AlertKeyword, p.ReportCount, p.VerificationLevel, p.LegalStatus, offerings.GetValueOrDefault(p.Id),
            p.RatingAverage, p.RatingCount, p.SubmittedAt, p.ApprovedAt, p.CreatedAt, documents.GetValueOrDefault(p.Id))).ToList();
    }

    public async Task<AdminProviderDetailDto> DetailAsync(ProviderProfile p, CancellationToken ct)
    {
        var summary = (await ProvidersAsync([p], ct))[0];
        var offerings = await db.Offerings.AsNoTracking().Where(o => o.ProviderId == p.Id).OrderBy(o => o.CreatedAt).ToListAsync(ct);
        var categoryIds = offerings.Select(o => o.CategoryId).Distinct().ToList();
        var categories = await db.Categories.AsNoTracking().Where(c => categoryIds.Contains(c.Id)).ToDictionaryAsync(c => c.Id, ct);
        var documents = await db.Documents.AsNoTracking().Where(d => d.ProviderId == p.Id).OrderByDescending(d => d.UploadedAt).ToListAsync(ct);
        var offeringIds = offerings.Select(o => o.Id).ToList();
        var reports = await db.Reports.AsNoTracking()
            .Where(r => (r.TargetType == ReportTarget.Profile && r.TargetId == p.Id) || (r.TargetType == ReportTarget.Offering && offeringIds.Contains(r.TargetId)))
            .OrderByDescending(r => r.CreatedAt).Take(50).ToListAsync(ct);
        return new AdminProviderDetailDto(summary, p.Bio, p.Phone, p.PhoneIsPublic, p.ContactPreference, p.Siret, p.Ifu, p.PostalCode, p.Latitude, p.Longitude,
            p.ServiceRadiusKm, p.ServesAtHome, p.HasPremises, p.QualificationDeclared, categories.Values.Any(c => c.RequiresQualification), p.ReviewNote,
            p.ResponseRate, await db.Requests.CountAsync(r => r.ProviderId == p.Id, ct),
            await db.Requests.CountAsync(r => r.ProviderId == p.Id && r.Status == RequestStatus.Completed, ct),
            offerings.Select(o => o.ToDto(categories)).ToList(), documents.Select(d => d.ToDto()).ToList(), await ReportsAsync(reports, ct));
    }

    public async Task<List<AdminOfferingDto>> OfferingsAsync(IReadOnlyList<ServiceOffering> offerings, CancellationToken ct)
    {
        var providerIds = offerings.Select(o => o.ProviderId).Distinct().ToList();
        var providers = await db.Providers.AsNoTracking().Where(p => providerIds.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
        var categoryIds = offerings.Select(o => o.CategoryId).Distinct().ToList();
        var categories = await db.Categories.AsNoTracking().Where(c => categoryIds.Contains(c.Id)).ToDictionaryAsync(c => c.Id, ct);
        return offerings.Select(o => new AdminOfferingDto(o.ToDto(categories), o.ProviderId, providers.GetValueOrDefault(o.ProviderId)?.DisplayName ?? "—",
            providers.GetValueOrDefault(o.ProviderId)?.Status ?? ProviderStatus.Draft, o.ModerationNote, o.ReportCount, o.CreatedAt, o.UpdatedAt)).ToList();
    }

    public async Task<List<AdminReviewDto>> ReviewsAsync(IReadOnlyList<Review> reviews, CancellationToken ct)
    {
        var providerIds = reviews.Select(r => r.ProviderId).Distinct().ToList();
        var providers = await db.Providers.AsNoTracking().Where(p => providerIds.Contains(p.Id)).ToDictionaryAsync(p => p.Id, p => p.DisplayName, ct);
        var names = await memberDirectory.GetNamesAsync(reviews.Select(r => r.AuthorId).Distinct(), ct);
        return reviews.Select(r => new AdminReviewDto(r.Id, r.ProviderId, providers.GetValueOrDefault(r.ProviderId) ?? "—",
            names.GetValueOrDefault(r.AuthorId) ?? "Membre supprimé", r.Rating, r.Comment, r.CreatedAt, r.Status, r.HiddenReason, r.ModerationNote,
            r.ReportCount, r.ProviderReply)).ToList();
    }

    public async Task<List<AdminReportDto>> ReportsAsync(IReadOnlyList<ServiceReport> reports, CancellationToken ct)
    {
        var ids = reports.Select(r => r.TargetId).Distinct().ToList();
        var profiles = await db.Providers.AsNoTracking().Where(p => ids.Contains(p.Id)).ToDictionaryAsync(p => p.Id, p => p.DisplayName, ct);
        var offerings = await db.Offerings.AsNoTracking().Where(o => ids.Contains(o.Id)).ToDictionaryAsync(o => o.Id, o => (o.Title, o.ProviderId), ct);
        var reviews = await db.Reviews.AsNoTracking().Where(r => ids.Contains(r.Id)).ToDictionaryAsync(r => r.Id, r => (r.Rating, r.Comment, r.ProviderId), ct);
        var names = await memberDirectory.GetNamesAsync(reports.Select(r => r.AuthorId).Distinct(), ct);
        return reports.Select(r =>
        {
            var (label, provider) = r.TargetType switch
            {
                ReportTarget.Profile => (profiles.GetValueOrDefault(r.TargetId) ?? "Profil supprimé", profiles.ContainsKey(r.TargetId) ? r.TargetId : (Guid?)null),
                ReportTarget.Offering => offerings.TryGetValue(r.TargetId, out var o) ? (o.Title, o.ProviderId) : ("Offre supprimée", (Guid?)null),
                _ => reviews.TryGetValue(r.TargetId, out var v) ? ($"Avis {v.Rating}/5 : {Text.Excerpt(v.Comment, 60)}", v.ProviderId) : ("Avis supprimé", (Guid?)null)
            };
            return new AdminReportDto(r.Id, r.TargetType, r.TargetId, label, provider, names.GetValueOrDefault(r.AuthorId) ?? "Membre supprimé", r.Reason,
                r.CreatedAt, r.Handled, r.Decision);
        }).ToList();
    }

    public async Task<List<AdminDocumentDto>> DocumentsAsync(IReadOnlyList<ProviderDocument> documents, CancellationToken ct)
    {
        var ids = documents.Select(d => d.ProviderId).Distinct().ToList();
        var providers = await db.Providers.AsNoTracking().Where(p => ids.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
        return documents.Select(d =>
        {
            var p = providers.GetValueOrDefault(d.ProviderId);
            return new AdminDocumentDto(d.ToDto(), d.ProviderId, p?.DisplayName ?? "—", p?.LegalStatus ?? LegalStatus.Individual, p?.Siret, p?.Ifu,
                p?.VerificationLevel ?? VerificationLevel.None);
        }).ToList();
    }
}

/// <summary>Décisions de modération communes : prestataire chargé, signalements clos, action journalisée.</summary>
/// <summary>Prestataire chargé pour une décision de la console.</summary>
public sealed class AdminProviderStore(IServicesDb db)
{
    public async Task<ProviderProfile> ProviderAsync(Guid id, CancellationToken ct) =>
        await db.Providers.FirstOrDefaultAsync(p => p.Id == id, ct) ?? throw new NotFoundException("Prestataire");
}

/// <summary>Décision de la console sur un prestataire : signalements clos, journal d'audit, notification, fiche à jour.</summary>
public sealed class ProviderDecisions(IServicesDb db, IAdminSession admin, AdminServicesReader reader, AdminProviderStore providerStore, ServiceReportsCloser reportsCloser)
{
    public async Task<AdminProviderDetailDto> DecideProviderAsync(Guid id, Action<ProviderProfile> decide, string action,
        Func<ProviderProfile, Task> notify, CancellationToken ct)
    {
        var provider = await providerStore.ProviderAsync(id, ct);
        decide(provider);
        await reportsCloser.CloseReportsAsync(ReportTarget.Profile, provider.Id, action, ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(action, "ProviderProfile", provider.Id, provider.DisplayName, ct);
        await notify(provider);
        return await reader.DetailAsync(provider, ct);
    }
}

/// <summary>Signalements d'un contenu clos d'un coup.</summary>
public sealed class ServiceReportsCloser(IServicesDb db)
{
    public async Task CloseReportsAsync(ReportTarget target, Guid id, string decision, CancellationToken ct)
    {
        foreach (var report in await db.Reports.Where(r => r.TargetType == target && r.TargetId == id && !r.Handled).ToListAsync(ct))
        {
            report.Close(decision);
        }
    }
}

/// <summary>Motif obligatoire d'une décision de modération.</summary>
public static class ModerationReason
{
    public static string Require(string? reason)
    {
        var text = (reason ?? string.Empty).Trim();
        return text.Length >= 3 ? text : throw new DomainException("Indiquez le motif.");
    }
}
