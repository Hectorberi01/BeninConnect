using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;

namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Suppression d'un prestataire et de tout ce qui s'y rattache.</summary>
public sealed class ProviderRemoval(IServicesDb db)
{
    /// <summary>Images et justificatifs du prestataire, à libérer avec sa suppression (publier avant DeleteProviderAsync).</summary>
    public async Task<(List<string> Images, List<string> Files)> FilesOfAsync(ProviderProfile profile, CancellationToken ct)
    {
        var images = (await db.Offerings.Where(o => o.ProviderId == profile.Id).Select(o => o.Images).ToListAsync(ct)).SelectMany(i => i).ToList();
        if (profile.PhotoPath is { } photo)
        {
            images.Add(photo);
        }

        var files = await db.Documents.Where(d => d.ProviderId == profile.Id).Select(d => d.FileName).ToListAsync(ct);
        return (images, files);
    }

    /// <summary>Efface le prestataire et tout ce qui s'y rattache (écritures directes : à appeler dans InTransactionAsync).</summary>
    public async Task DeleteProviderAsync(ProviderProfile profile, CancellationToken ct)
    {
        var offeringIds = await db.Offerings.Where(o => o.ProviderId == profile.Id).Select(o => o.Id).ToListAsync(ct);
        var reviewIds = await db.Reviews.Where(r => r.ProviderId == profile.Id).Select(r => r.Id).ToListAsync(ct);
        await db.Reports.Where(r => (r.TargetType == ReportTarget.Profile && r.TargetId == profile.Id)
            || (r.TargetType == ReportTarget.Offering && offeringIds.Contains(r.TargetId))
            || (r.TargetType == ReportTarget.Review && reviewIds.Contains(r.TargetId))).ExecuteDeleteAsync(ct);
        await db.Documents.Where(d => d.ProviderId == profile.Id).ExecuteDeleteAsync(ct);
        await db.Reviews.Where(r => r.ProviderId == profile.Id).ExecuteDeleteAsync(ct);
        await db.Requests.Where(r => r.ProviderId == profile.Id).ExecuteDeleteAsync(ct);
        await db.Favorites.Where(f => f.ProviderId == profile.Id).ExecuteDeleteAsync(ct);
        await db.Offerings.Where(o => o.ProviderId == profile.Id).ExecuteDeleteAsync(ct);
        await db.Providers.Where(p => p.Id == profile.Id).ExecuteDeleteAsync(ct);
    }
}
