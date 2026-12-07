import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_hidden_reason.dart';

/// Mon trajet avec les réservations reçues.
class MyTrip {
  const MyTrip({required this.detail, required this.bookings, required this.pendingCount});

  final TripDetail detail;
  final List<Booking> bookings;
  final int pendingCount;

  /// Modifiable tant qu'aucune réservation n'est acceptée, livrée ou en litige.
  bool get editable =>
      detail.trip.isActive &&
      !bookings.any((b) => const {BookingStatus.accepted, BookingStatus.delivered, BookingStatus.disputed}.contains(b.status));

  bool get hidden => detail.hiddenReason != TripHiddenReason.none;
}
