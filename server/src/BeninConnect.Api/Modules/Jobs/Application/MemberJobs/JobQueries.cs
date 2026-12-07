using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs;

/// <summary>Lecture commune aux membres et à l'aperçu de la console : mêmes règles d'affichage.</summary>
public static class JobQueries
{
    /// <summary>Ce que voient les membres : actives, non masquées, hors doublons.</summary>
    public static IQueryable<JobOffer> Visible(IQueryable<JobOffer> offers) =>
        offers.AsNoTracking().Where(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null);

    public static async Task<(List<JobOffer> Items, string? Next)> SearchAsync(IQueryable<JobOffer> visible, JobSearchQuery r, CancellationToken ct)
    {
        var take = Math.Clamp(r.Take, 1, 50);
        var query = visible;
        if (Text.Like(r.Q) is { } q)
        {
            var pattern = $"%{q.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_")}%";
            query = query.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.CompanyName ?? "", pattern, "\\"));
        }

        if (!string.IsNullOrWhiteSpace(r.Country))
        {
            var country = r.Country.Trim().ToUpperInvariant();
            query = query.Where(o => o.Country == country);
        }

        if (!string.IsNullOrWhiteSpace(r.Department))
        {
            var department = r.Department.Trim().ToUpperInvariant();
            query = query.Where(o => o.Department == department);
        }

        if (r.Contract is { } contract)
        {
            query = query.Where(o => o.ContractType == contract);
        }

        if (r.Remote == true)
        {
            query = query.Where(o => o.IsRemote);
        }

        if (r.Source is { } source)
        {
            query = query.Where(o => o.Source == source);
        }

        if (JobCursor.Decode(r.Cursor) is { } cursor)
        {
            var (after, number) = cursor;
            query = query.Where(o => o.PublishedAt < after || (o.PublishedAt == after && o.Number < number));
        }

        var page = await query.OrderByDescending(o => o.PublishedAt).ThenByDescending(o => o.Number).Take(take + 1).ToListAsync(ct);
        var items = page.Take(take).ToList();
        return (items, page.Count > take ? JobCursor.Encode(items[^1].PublishedAt, items[^1].Number) : null);
    }

    /// <summary>Offre expirée : encore lisible (favoris) ; masquée ou doublon : introuvable.</summary>
    public static async Task<JobOffer> FindReadableAsync(IQueryable<JobOffer> offers, Guid id, CancellationToken ct) =>
        await offers.AsNoTracking().FirstOrDefaultAsync(o => o.Id == id && o.Status != JobOfferStatus.Hidden && o.DuplicateOfId == null, ct)
        ?? throw new NotFoundException("Offre");

    public static async Task<JobFiltersDto> FiltersAsync(IQueryable<JobOffer> visible, CancellationToken ct)
    {
        var total = await visible.CountAsync(ct);
        var remote = await visible.CountAsync(o => o.IsRemote, ct);
        // Regroupement en base, tri en mémoire (EF ne trie pas sur un record projeté)
        var countries = (await visible.Where(o => o.Country != "").GroupBy(o => o.Country)
                .Select(g => new { g.Key, Count = g.Count() }).ToListAsync(ct))
            .OrderByDescending(x => x.Count).Select(x => new LabelCount(x.Key, x.Count)).ToList();
        var departments = (await visible.Where(o => o.Country == "FR" && o.Department != null).GroupBy(o => o.Department!)
                .Select(g => new { g.Key, Count = g.Count() }).ToListAsync(ct))
            .OrderBy(x => x.Key, StringComparer.Ordinal).Select(x => new LabelCount(x.Key, x.Count)).ToList();
        var contracts = await visible.GroupBy(o => o.ContractType).Select(g => new { g.Key, Count = g.Count() }).ToListAsync(ct);
        var sources = await visible.GroupBy(o => o.Source).Select(g => new { g.Key, Count = g.Count() }).ToListAsync(ct);
        return new JobFiltersDto(total, remote, countries, departments,
            contracts.OrderBy(c => c.Key).Select(c => new LabelCount(c.Key.ToString(), c.Count)).ToList(),
            sources.OrderBy(s => s.Key).Select(s => new LabelCount(s.Key.ToString(), s.Count)).ToList());
    }

    public static JobOfferDto Detail(JobOffer o, bool favorite, bool reported) =>
        new(o.Id, o.Title, o.Description, o.CompanyName, o.CompanyLogoUrl, o.LocationLabel, o.Country, o.Department, o.PostalCode, o.Latitude,
            o.Longitude, o.ContractType, o.ContractLabel, o.IsRemote, o.WorkingTime, o.SalaryLabel, o.SectorLabel, o.ApplyUrl, o.Source, o.SourceLabel,
            o.PublishedAt, o.ClosingAt, o.Status, favorite, reported);
}
