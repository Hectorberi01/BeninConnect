using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Identity.Domain.Events;

/// <summary>Email confirmé par le code reçu (traduit en MemberVerified pour les autres modules).</summary>
public sealed record EmailVerified(Guid UserId) : IDomainEvent;
