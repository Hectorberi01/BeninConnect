using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.Queries;

public sealed record GetAdminEventsQuery(string? Search, bool IncludePast = false) : IQuery<IReadOnlyList<AdminEventDto>>;
