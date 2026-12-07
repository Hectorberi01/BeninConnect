using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Moderation.Application.Commands;

/// <summary>Signalement par un membre (publication, commentaire, membre ou communauté).</summary>
public sealed record CreateReportCommand(ReportTargetType TargetType, Guid TargetId, ReportReason Reason, string? Details) : ICommand<ReportCreatedDto>;
