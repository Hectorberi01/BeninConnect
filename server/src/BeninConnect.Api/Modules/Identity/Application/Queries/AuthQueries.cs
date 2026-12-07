using System.Security.Cryptography;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

public sealed record GetMeQuery : IQuery<UserDto>;
