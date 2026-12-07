using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Queries;

public sealed record GetAdminStatsQuery : IQuery<AdminStatsDto>;
