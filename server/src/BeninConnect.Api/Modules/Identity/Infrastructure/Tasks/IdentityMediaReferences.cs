using BeninConnect.Modules.Identity.Application;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Infrastructure;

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
