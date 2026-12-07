import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_hidden_reason.dart';

/// Détail d'un trajet, avec ma réservation éventuelle.
class TripDetail {
  const TripDetail({
    required this.trip,
    required this.travelerDeliveries,
    required this.canBook,
    required this.hiddenReason,
    required this.createdAt,
    this.dropOffZones,
    this.notes,
    this.myBooking,
  });

  final TripCard trip;
  final String? dropOffZones;
  final String? notes;
  final int travelerDeliveries;
  final Booking? myBooking;
  final bool canBook;
  final TripHiddenReason hiddenReason;
  final DateTime createdAt;
}
