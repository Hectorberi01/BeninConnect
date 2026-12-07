using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

public sealed class CreateCommunityHandler(ICommunitiesDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<CreateCommunityCommand, CommunityDto>
{
    public async Task<CommunityDto> Handle(CreateCommunityCommand request, CancellationToken ct)
    {
        var name = request.Name.Trim();
        if (await db.Communities.AnyAsync(c => c.Name.ToLower() == name.ToLower(), ct))
        {
            throw new ConflictException("Une communauté porte déjà ce nom.");
        }

        var community = Community.Create(
            Guid.NewGuid(), name, request.Description, request.Category, request.Country, request.City,
            request.Visibility, request.CoverImage ?? "Covers/community_01.jpg", me.Id, clock.GetUtcNow());

        db.Communities.Add(community);
        await db.SaveChangesAsync(ct);
        return community.ToDto();
    }
}
