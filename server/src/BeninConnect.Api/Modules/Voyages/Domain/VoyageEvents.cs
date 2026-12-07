using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Voyages.Domain;

// Faits levés par les réservations, les trajets et les avis. Traités au SaveChangesAsync, dans la même transaction :
// les handlers de la couche Application en tirent les notifications.

/// <summary>Nouvelle demande de réservation.</summary>
public sealed record BookingRequested(Booking Booking) : IDomainEvent;

/// <summary>Réservation acceptée : la conversation entre le voyageur et l'expéditeur est ouverte.</summary>
public sealed record BookingConversationOpened(Booking Booking) : IDomainEvent;

public sealed record BookingDeclined(Booking Booking) : IDomainEvent;

/// <summary>Annulée par l'expéditeur ou le voyageur (ActorId).</summary>
public sealed record BookingCancelled(Booking Booking, Guid ActorId) : IDomainEvent;

/// <summary>Annulée avec le trajet.</summary>
public sealed record BookingCancelledByTrip(Booking Booking) : IDomainEvent;

/// <summary>Annulée parce que l'expéditeur a supprimé son compte.</summary>
public sealed record BookingCancelledBySenderDeletion(Booking Booking) : IDomainEvent;

/// <summary>Demande restée sans réponse avant le départ.</summary>
public sealed record BookingExpired(Booking Booking) : IDomainEvent;

public sealed record BookingDelivered(Booking Booking) : IDomainEvent;

/// <summary>Cet essai vient de bloquer le code de remise.</summary>
public sealed record DeliveryCodeLocked(Booking Booking) : IDomainEvent;

/// <summary>Litige ouvert par l'expéditeur ou le voyageur (ActorId).</summary>
public sealed record BookingDisputed(Booking Booking, Guid ActorId) : IDomainEvent;

public sealed record DisputeResolved(Booking Booking, DisputeOutcome Outcome) : IDomainEvent;

/// <summary>Trajet masqué par la modération (pas par les signalements ni la suspension).</summary>
public sealed record TripHiddenByAdmin(Trip Trip) : IDomainEvent;

/// <summary>Veille du départ (une seule fois par trajet).</summary>
public sealed record DepartureTomorrow(Trip Trip) : IDomainEvent;

public sealed record TripReviewPosted(TripReview Review) : IDomainEvent;
