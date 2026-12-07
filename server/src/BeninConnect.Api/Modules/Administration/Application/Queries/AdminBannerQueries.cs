using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed record GetAppBannersQuery : IQuery<IReadOnlyList<AppBannerDto>>;

public sealed record GetBannersQuery : IQuery<IReadOnlyList<BannerDto>>;
