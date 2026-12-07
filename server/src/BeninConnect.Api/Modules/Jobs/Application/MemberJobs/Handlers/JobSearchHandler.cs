using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.Handlers;

public sealed class JobSearchHandler(MemberJobSupport support) : IRequestHandler<JobSearchQuery, JobPageDto>
{
    public async Task<JobPageDto> Handle(JobSearchQuery r, CancellationToken ct)
    {
        var (items, next) = await JobQueries.SearchAsync(support.Visible, r, ct);
        var favorites = await support.FavoritesAsync(items.Select(o => o.Id), ct);
        return new JobPageDto(items.Select(o => MemberJobSupport.Summary(o, favorites.Contains(o.Id))).ToList(), next);
    }
}
