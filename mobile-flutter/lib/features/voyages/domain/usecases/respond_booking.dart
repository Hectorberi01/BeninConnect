import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_action.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class RespondBooking {
  const RespondBooking(this._r);

  final VoyagesRepository _r;

  Future<Booking> call(String id, BookingAction action, {String? reason}) =>
      _r.respondBooking(id, action, reason: reason);
}
