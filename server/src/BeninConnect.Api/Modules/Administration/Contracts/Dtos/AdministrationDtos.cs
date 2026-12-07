using Microsoft.AspNetCore.Builder;

namespace BeninConnect.Modules.Administration.Contracts;

public sealed record AdminInfo(Guid Id, string DisplayName, string Role);
