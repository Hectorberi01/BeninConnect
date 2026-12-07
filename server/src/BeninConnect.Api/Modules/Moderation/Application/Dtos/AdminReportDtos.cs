using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Modules.Moderation.Domain.Reports;

namespace BeninConnect.Modules.Moderation.Application.Dtos;

public sealed record AdminReportDto(
    Guid Id, ReportTargetType TargetType, Guid TargetId, string TargetPreview, string? TargetAuthorName, Guid? PostId, bool TargetExists,
    ReportReason Reason, string Details, string ReporterName, ReportStatus Status, DateTimeOffset CreatedAt, DateTimeOffset? ClosedAt,
    string Resolution, int SameTargetOpenCount);
