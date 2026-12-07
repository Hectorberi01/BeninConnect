using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Identity.Application.Dtos;

public sealed record AuthResponse(string Token, UserDto User);
