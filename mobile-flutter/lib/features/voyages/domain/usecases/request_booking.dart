import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_input.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class RequestBooking {
  const RequestBooking(this._r);

  final VoyagesRepository _r;

  Future<Booking> call(String tripId, BookingInput input) => _r.requestBooking(tripId, input);
}
