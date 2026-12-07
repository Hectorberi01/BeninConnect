using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class GetJobFiltersHandler(MemberJobSupport support) : IRequestHandler<GetJobFiltersQuery, JobFiltersDto>
{
    public Task<JobFiltersDto> Handle(GetJobFiltersQuery r, CancellationToken ct) => JobQueries.FiltersAsync(support.Visible, ct);
}
