import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

/// id null : nouveau trajet.
class SaveTrip {
  const SaveTrip(this._r);

  final VoyagesRepository _r;

  Future<TripDetail> call(String? id, TripInput input) => _r.saveTrip(id, input);
}
