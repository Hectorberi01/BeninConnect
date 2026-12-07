using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

public sealed class GetCommunityHandler(CommunitySupport support) : IRequestHandler<GetCommunityQuery, CommunityDto>
{
    public async Task<CommunityDto> Handle(GetCommunityQuery request, CancellationToken ct) =>
        (await support.Read.FirstOrDefaultAsync(c => c.Id == request.Id, ct) ?? throw new NotFoundException("Communauté")).ToDto();
}
