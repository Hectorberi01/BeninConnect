import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_person.dart';

/// Réservation de kilos, vue de l'expéditeur ou du voyageur.
class Booking {
  const Booking({
    required this.id,
    required this.tripId,
    required this.fromCity,
    required this.toCity,
    required this.departureDate,
    required this.tripStatus,
    required this.sender,
    required this.traveler,
    required this.iAmTraveler,
    required this.weightKg,
    required this.category,
    required this.description,
    required this.status,
    required this.hasCode,
    required this.codeLocked,
    required this.createdAt,
    required this.canReview,
    this.declineReason,
    this.conversationId,
    this.disputeReason,
    this.resolutionNote,
  });

  final String id;
  final String tripId;
  final String fromCity;
  final String toCity;
  final DateTime departureDate;
  final TripStatus tripStatus;
  final VoyagePerson sender;
  final VoyagePerson traveler;
  final bool iAmTraveler;
  final double weightKg;
  final ParcelCategory category;
  final String description;
  final BookingStatus status;
  final String? declineReason;
  final String? conversationId;

  /// Un code de remise valide existe.
  final bool hasCode;

  /// Trop d'essais : il faut un nouveau code.
  final bool codeLocked;
  final DateTime createdAt;
  final String? disputeReason;
  final String? resolutionNote;
  final bool canReview;

  VoyagePerson get other => iAmTraveler ? sender : traveler;

  bool get isOpen => status == BookingStatus.pending || status == BookingStatus.accepted;
}
