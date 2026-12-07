using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

public sealed record GetUserQuery(Guid Id) : IQuery<UserDto>;

public sealed record GetUsersByIdsQuery(IReadOnlyList<Guid> Ids) : IQuery<IReadOnlyList<UserDto>>;

public sealed record SearchUsersQuery(string? Search) : IQuery<IReadOnlyList<UserDto>>;

public sealed record GetInterestsQuery : IQuery<IReadOnlyList<string>>;
