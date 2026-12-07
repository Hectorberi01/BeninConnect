using Microsoft.AspNetCore.Builder;
using BeninConnect.Modules.Administration.Contracts.Dtos;

namespace BeninConnect.Modules.Administration.Contracts;

/// <summary>Administrateur de la requête courante, vérification de droits et journal d'audit.</summary>
public interface IAdminSession
{
    Task<AdminInfo> GetAsync(CancellationToken ct);

    Task RequireAsync(Permission permission, CancellationToken ct);

    /// <summary>Enregistre immédiatement l'entrée (à appeler après la modification).</summary>
    Task LogAsync(string action, string targetType, Guid? targetId, string details, CancellationToken ct);
}
