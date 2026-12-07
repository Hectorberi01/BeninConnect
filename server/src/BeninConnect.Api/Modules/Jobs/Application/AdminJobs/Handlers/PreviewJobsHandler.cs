using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.MemberJobs;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class PreviewJobsHandler(IJobsDb db) : IRequestHandler<PreviewJobsQuery, JobPageDto>
{
    public async Task<JobPageDto> Handle(PreviewJobsQuery request, CancellationToken ct)
    {
        var (items, next) = await JobQueries.SearchAsync(JobQueries.Visible(db.Offers), request.Search, ct);
        return new JobPageDto(items.Select(o => MemberJobSupport.Summary(o, false)).ToList(), next);
    }
}
