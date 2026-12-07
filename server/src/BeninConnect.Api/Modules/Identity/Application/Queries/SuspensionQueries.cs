using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Membre suspendu : ses jetons en cours sont refusés (vérifié à chaque requête authentifiée).</summary>
public sealed record IsMemberSuspendedQuery(Guid UserId) : IQuery<bool>;
