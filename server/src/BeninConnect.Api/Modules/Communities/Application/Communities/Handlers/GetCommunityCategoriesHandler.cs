using BeninConnect.Shared.Application;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class GetCommunityCategoriesHandler() : IRequestHandler<GetCommunityCategoriesQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetCommunityCategoriesQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(CommunitiesCatalog.Categories);
}
