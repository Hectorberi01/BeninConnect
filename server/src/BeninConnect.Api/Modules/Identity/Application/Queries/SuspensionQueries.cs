using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

/// <summary>Membre suspendu : ses jetons en cours sont refusés (vérifié à chaque requête authentifiée).</summary>
public sealed record IsMemberSuspendedQuery(Guid UserId) : IQuery<bool>;
