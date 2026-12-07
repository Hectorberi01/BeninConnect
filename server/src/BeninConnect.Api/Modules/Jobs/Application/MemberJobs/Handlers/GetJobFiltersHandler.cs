using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.Handlers;

public sealed class GetJobFiltersHandler(MemberJobSupport support) : IRequestHandler<GetJobFiltersQuery, JobFiltersDto>
{
    public Task<JobFiltersDto> Handle(GetJobFiltersQuery r, CancellationToken ct) => JobQueries.FiltersAsync(support.Visible, ct);
}
