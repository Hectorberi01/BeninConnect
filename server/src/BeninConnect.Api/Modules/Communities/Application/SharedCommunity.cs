using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

/// <summary>Présentation d'une communauté sur la page de partage : jamais son contenu.</summary>
public sealed record SharedCommunityDto(
    Guid Id, string Name, string Category, string Description, string City, string Country, bool IsPrivate, string? CoverImageUrl, int MemberCount);

/// <summary>null : introuvable.</summary>
public sealed record GetSharedCommunityQuery(Guid Id) : IQuery<SharedCommunityDto?>;

public sealed class GetSharedCommunityHandler(ICommunitiesDb db, IMediaModule media) : IRequestHandler<GetSharedCommunityQuery, SharedCommunityDto?>
{
    public async Task<SharedCommunityDto?> Handle(GetSharedCommunityQuery request, CancellationToken ct)
    {
        var community = await db.Communities.AsNoTracking().Where(c => c.Id == request.Id)
            .Select(c => new SharedCommunityDto(c.Id, c.Name, c.Category, c.Description, c.City, c.Country,
                c.Visibility == CommunityVisibility.Private, c.CoverImage, c.Members.Count))
            .FirstOrDefaultAsync(ct);
        return community is null ? null : community with { CoverImageUrl = media.ImageUrl(community.CoverImageUrl) };
    }
}
