import 'package:beninconnect/features/voyages/domain/entities/my_trip.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetMyTrips {
  const GetMyTrips(this._r);

  final VoyagesRepository _r;

  Future<List<MyTrip>> call() => _r.getMyTrips();
}
