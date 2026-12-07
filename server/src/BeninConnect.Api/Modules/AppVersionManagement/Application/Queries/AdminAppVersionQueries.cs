using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Queries;

public sealed record GetAppVersionsOverviewQuery : IQuery<AppVersionsOverviewDto>;

public sealed record GetInstallationsQuery(UpdateStatus? Status, string? Platform, Guid? UserId, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminInstallationDto>>;

public sealed record GetCampaignsQuery(int Skip = 0, int Take = 20) : IQuery<PagedResult<CampaignDto>>;

public sealed record GetCampaignQuery(Guid Id) : IQuery<CampaignDetailDto>;
