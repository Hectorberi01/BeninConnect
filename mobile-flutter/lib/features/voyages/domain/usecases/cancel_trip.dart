import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

/// Les réservations en cours sont annulées.
class CancelTrip {
  const CancelTrip(this._r);

  final VoyagesRepository _r;

  Future<void> call(String id) => _r.cancelTrip(id);
}
