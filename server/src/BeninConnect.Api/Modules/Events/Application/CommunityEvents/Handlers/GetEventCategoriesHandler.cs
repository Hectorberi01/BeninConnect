using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetEventCategoriesHandler() : IRequestHandler<GetEventCategoriesQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetEventCategoriesQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(EventsCatalog.Categories);
}
