using System.Security.Cryptography;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

public sealed record GetMeQuery : IQuery<UserDto>;
