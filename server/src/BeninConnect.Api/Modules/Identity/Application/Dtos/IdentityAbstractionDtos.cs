using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;

namespace BeninConnect.Modules.Identity.Application;

public sealed record AuthResponse(string Token, UserDto User);
