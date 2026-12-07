using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class GetJobsAdminOverviewHandler(JobsAdminOverview overview) : IRequestHandler<GetJobsAdminOverviewQuery, JobsAdminOverviewDto>
{
    public Task<JobsAdminOverviewDto> Handle(GetJobsAdminOverviewQuery request, CancellationToken ct) => overview.ReadAsync(ct);
}
