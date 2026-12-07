using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Identity.Domain;

/// <summary>Email confirmé par le code reçu (traduit en MemberVerified pour les autres modules).</summary>
public sealed record EmailVerified(Guid UserId) : IDomainEvent;
