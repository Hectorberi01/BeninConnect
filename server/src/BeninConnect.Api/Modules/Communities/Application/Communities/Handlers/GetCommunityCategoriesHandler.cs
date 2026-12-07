using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

public sealed class GetCommunityCategoriesHandler() : IRequestHandler<GetCommunityCategoriesQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetCommunityCategoriesQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(CommunitiesCatalog.Categories);
}
