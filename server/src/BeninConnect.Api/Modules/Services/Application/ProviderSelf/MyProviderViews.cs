using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.ValueObjects;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Services.Application.ProviderSelf;

/// <summary>Profil prestataire vu par son propriétaire : offres et justificatifs.</summary>
public sealed class MyProviderViews(IServicesDb db)
{
    public async Task<MyProviderDto> DescribeAsync(ProviderProfile profile, CancellationToken ct)
    {
        var offerings = await db.Offerings.AsNoTracking().Where(o => o.ProviderId == profile.Id).OrderBy(o => o.CreatedAt).ToListAsync(ct);
        var ids = offerings.Select(o => o.CategoryId).Distinct().ToList();
        var categories = await db.Categories.AsNoTracking().Where(c => ids.Contains(c.Id)).ToDictionaryAsync(c => c.Id, ct);
        var documents = await db.Documents.AsNoTracking().Where(d => d.ProviderId == profile.Id).OrderByDescending(d => d.UploadedAt).ToListAsync(ct);
        return profile.ToMine(offerings.Select(o => o.ToDto(categories)).ToList(), documents.Select(d => d.ToDto()).ToList());
    }

    public static OfferingDetails Details(ServiceOffering o) =>
        new(o.CategoryId, o.Title, o.Description, o.PriceType, o.PriceAmount, o.DurationMinutes, o.Images, o.IsActive);
}
