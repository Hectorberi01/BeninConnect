using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

public sealed class GetInterestsHandler() : IRequestHandler<GetInterestsQuery, IReadOnlyList<string>>
{
    public Task<IReadOnlyList<string>> Handle(GetInterestsQuery request, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<string>>(IdentityCatalog.Interests);
}
