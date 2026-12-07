using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Contracts.Dtos;

namespace BeninConnect.Modules.Messaging.Application.MessageEncryption;

/// <summary>Rôles SuperAdmin, Admin et Développeur ; le lancement est journalisé. Outils communs à ses handlers.</summary>
public sealed class MessageEncryptionSupport(IAdminSession admin)
{
    public static readonly string[] Roles = ["SuperAdmin", "Admin", "Developer"];

    public async Task<AdminInfo> EnsureRoleAsync(CancellationToken ct)
    {
        var who = await admin.GetAsync(ct);
        return Roles.Contains(who.Role) ? who : throw new ForbiddenException("Réservé aux administrateurs.");
    }
}
