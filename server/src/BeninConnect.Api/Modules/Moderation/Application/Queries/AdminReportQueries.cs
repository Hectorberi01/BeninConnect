using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Moderation.Application.Queries;

public sealed record GetAdminReportsQuery(ReportStatus? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReportDto>>;
