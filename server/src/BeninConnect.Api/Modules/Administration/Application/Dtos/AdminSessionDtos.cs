using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Application.Dtos;

public sealed record AdminMeDto(Guid Id, string Email, string DisplayName, AdminRole Role, IReadOnlyList<Permission> Permissions);

public sealed record AdminAuthResponse(string Token, AdminMeDto Admin);

public sealed record AdminAccountDto(Guid Id, string Email, string DisplayName, AdminRole Role, bool IsActive, DateTimeOffset CreatedAt, DateTimeOffset? LastLoginAt);

public sealed record AuditEntryDto(Guid Id, string AdminName, string Action, string TargetType, Guid? TargetId, string Details, DateTimeOffset At);
