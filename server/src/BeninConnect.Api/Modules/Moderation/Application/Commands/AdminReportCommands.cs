using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Moderation.Application;

public sealed record ResolveReportCommand(Guid Id, ReportDecision Decision, string? Note) : ICommand<AdminReportDto>;
