import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetMyBookings {
  const GetMyBookings(this._r);

  final VoyagesRepository _r;

  Future<List<Booking>> call() => _r.getMyBookings();
}
