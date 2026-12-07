using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class PreviewJobsHandler(IJobsDb db) : IRequestHandler<PreviewJobsQuery, JobPageDto>
{
    public async Task<JobPageDto> Handle(PreviewJobsQuery request, CancellationToken ct)
    {
        var (items, next) = await JobQueries.SearchAsync(JobQueries.Visible(db.Offers), request.Search, ct);
        return new JobPageDto(items.Select(o => MemberJobSupport.Summary(o, false)).ToList(), next);
    }
}
