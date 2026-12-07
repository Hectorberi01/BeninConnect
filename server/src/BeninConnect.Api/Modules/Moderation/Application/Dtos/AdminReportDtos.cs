using BeninConnect.Modules.Moderation.Domain;

namespace BeninConnect.Modules.Moderation.Application;

public sealed record AdminReportDto(
    Guid Id, ReportTargetType TargetType, Guid TargetId, string TargetPreview, string? TargetAuthorName, Guid? PostId, bool TargetExists,
    ReportReason Reason, string Details, string ReporterName, ReportStatus Status, DateTimeOffset CreatedAt, DateTimeOffset? ClosedAt,
    string Resolution, int SameTargetOpenCount);
