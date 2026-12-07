using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>Outils communs aux handlers de ce cas d'usage.</summary>
public sealed class AdminAccountSupport()
{
    public static AdminAccountDto ToDto(AdminUser a) => new(a.Id, a.Email, a.DisplayName, a.Role, a.IsActive, a.CreatedAt, a.LastLoginAt);
}
