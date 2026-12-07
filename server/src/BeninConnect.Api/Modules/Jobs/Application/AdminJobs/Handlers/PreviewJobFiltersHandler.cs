using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.MemberJobs;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class PreviewJobFiltersHandler(IJobsDb db) : IRequestHandler<PreviewJobFiltersQuery, JobFiltersDto>
{
    public Task<JobFiltersDto> Handle(PreviewJobFiltersQuery request, CancellationToken ct) => JobQueries.FiltersAsync(JobQueries.Visible(db.Offers), ct);
}
