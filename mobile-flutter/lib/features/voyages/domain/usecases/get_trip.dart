import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetTrip {
  const GetTrip(this._r);

  final VoyagesRepository _r;

  Future<TripDetail> call(String id) => _r.getTrip(id);
}
