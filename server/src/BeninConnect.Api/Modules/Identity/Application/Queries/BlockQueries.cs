using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

/// <summary>Membres bloqués par le membre connecté, du plus récent au plus ancien.</summary>
public sealed record GetBlockedUsersQuery : IQuery<IReadOnlyList<UserDto>>;
