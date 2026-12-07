using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Moderation.Application.Commands;

public sealed record ResolveReportCommand(Guid Id, ReportDecision Decision, string? Note) : ICommand<AdminReportDto>;
