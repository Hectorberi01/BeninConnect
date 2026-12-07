using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBanners.Handlers;

public sealed class GetBannersHandler(BannerSupport support) : IRequestHandler<GetBannersQuery, IReadOnlyList<BannerDto>>
{
    public async Task<IReadOnlyList<BannerDto>> Handle(GetBannersQuery q, CancellationToken ct) => await support.ListAsync(ct);
}
