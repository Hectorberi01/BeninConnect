using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed class GetBannersHandler(BannerSupport support) : IRequestHandler<GetBannersQuery, IReadOnlyList<BannerDto>>
{
    public async Task<IReadOnlyList<BannerDto>> Handle(GetBannersQuery q, CancellationToken ct) => await support.ListAsync(ct);
}
