using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class GetJobsAdminOverviewHandler(JobsAdminOverview overview) : IRequestHandler<GetJobsAdminOverviewQuery, JobsAdminOverviewDto>
{
    public Task<JobsAdminOverviewDto> Handle(GetJobsAdminOverviewQuery request, CancellationToken ct) => overview.ReadAsync(ct);
}
