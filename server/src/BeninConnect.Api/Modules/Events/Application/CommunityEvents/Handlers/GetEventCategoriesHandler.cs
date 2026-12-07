using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetEventCategoriesHandler() : IRequestHandler<GetEventCategoriesQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetEventCategoriesQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(EventsCatalog.Categories);
}
