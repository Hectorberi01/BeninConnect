using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Queries;

/// <summary>Rôle d'un administrateur actif (null : inconnu ou désactivé), vérifié à chaque requête de la console.</summary>
public sealed record GetActiveAdminRoleQuery(Guid AdminId) : IQuery<AdminRole?>;
