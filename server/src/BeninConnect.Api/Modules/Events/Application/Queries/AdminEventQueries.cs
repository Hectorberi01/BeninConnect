using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Events.Application;

public sealed record GetAdminEventsQuery(string? Search, bool IncludePast = false) : IQuery<IReadOnlyList<AdminEventDto>>;
