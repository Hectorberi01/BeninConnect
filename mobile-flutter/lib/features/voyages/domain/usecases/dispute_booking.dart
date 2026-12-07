import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class DisputeBooking {
  const DisputeBooking(this._r);

  final VoyagesRepository _r;

  Future<Booking> call(String bookingId, String reason) => _r.dispute(bookingId, reason);
}
