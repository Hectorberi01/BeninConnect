using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class PreviewJobFiltersHandler(IJobsDb db) : IRequestHandler<PreviewJobFiltersQuery, JobFiltersDto>
{
    public Task<JobFiltersDto> Handle(PreviewJobFiltersQuery request, CancellationToken ct) => JobQueries.FiltersAsync(JobQueries.Visible(db.Offers), ct);
}
