using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>Rôle d'un administrateur actif (null : inconnu ou désactivé), vérifié à chaque requête de la console.</summary>
public sealed record GetActiveAdminRoleQuery(Guid AdminId) : IQuery<AdminRole?>;
