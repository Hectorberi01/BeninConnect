using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Communities;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application;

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
