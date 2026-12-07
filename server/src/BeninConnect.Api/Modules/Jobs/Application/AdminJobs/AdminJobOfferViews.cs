using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs;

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
