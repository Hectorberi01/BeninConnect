using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Services.Domain;

// Faits levés par les demandes, les avis et les profils prestataires. Traités au SaveChangesAsync, dans la même transaction :
// les handlers de la couche Application en tirent les notifications.

/// <summary>Nouvelle demande (la conversation est rattachée avant l'enregistrement).</summary>
public sealed record ServiceRequested(ServiceRequest Request, string OfferingTitle) : IDomainEvent;

public sealed record ServiceRequestAccepted(ServiceRequest Request) : IDomainEvent;

public sealed record ServiceRequestDeclined(ServiceRequest Request) : IDomainEvent;

/// <summary>Prestation déclarée terminée par le client ou le prestataire (CompletedBy).</summary>
public sealed record ServiceRequestCompleted(ServiceRequest Request) : IDomainEvent;

public sealed record ServiceRequestCancelled(ServiceRequest Request) : IDomainEvent;

/// <summary>Rappel d'avis au client (une seule fois).</summary>
public sealed record ReviewReminderDue(ServiceRequest Request) : IDomainEvent;

public sealed record ReviewPosted(Review Review, Guid ProviderUserId) : IDomainEvent;

public sealed record ProviderApproved(ProviderProfile Provider) : IDomainEvent;

/// <summary>Profil renvoyé en brouillon avec le motif (ReviewNote).</summary>
public sealed record ProviderRejected(ProviderProfile Provider) : IDomainEvent;

/// <summary>Prestataire suspendu avec le motif (ReviewNote).</summary>
public sealed record ProviderSuspended(ProviderProfile Provider) : IDomainEvent;
