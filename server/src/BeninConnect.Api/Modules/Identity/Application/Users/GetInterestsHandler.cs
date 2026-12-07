using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Users;

public sealed class GetInterestsHandler() : IRequestHandler<GetInterestsQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetInterestsQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(IdentityCatalog.Interests);
}
