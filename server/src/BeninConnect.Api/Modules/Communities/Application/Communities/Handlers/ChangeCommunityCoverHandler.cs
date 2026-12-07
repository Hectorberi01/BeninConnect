using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

public sealed class ChangeCommunityCoverHandler(ICommunitiesDb db, ICurrentUser me, CommunitySupport support) : IRequestHandler<ChangeCommunityCoverCommand, CommunityDto>
{
    public async Task<CommunityDto> Handle(ChangeCommunityCoverCommand request, CancellationToken ct)
    {
        var community = await support.LoadAsync(request.CommunityId, ct);
        community.ChangeCover(me.Id, request.CoverImage);
        await db.SaveChangesAsync(ct);
        return community.ToDto();
    }
}
