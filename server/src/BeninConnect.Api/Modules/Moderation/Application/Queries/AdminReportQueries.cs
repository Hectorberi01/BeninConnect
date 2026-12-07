using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Moderation.Application;

public sealed record GetAdminReportsQuery(ReportStatus? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReportDto>>;
