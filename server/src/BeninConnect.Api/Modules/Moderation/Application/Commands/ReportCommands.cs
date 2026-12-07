using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Signalement par un membre (publication, commentaire, membre ou communauté).</summary>
public sealed record CreateReportCommand(ReportTargetType TargetType, Guid TargetId, ReportReason Reason, string? Details) : ICommand<ReportCreatedDto>;
