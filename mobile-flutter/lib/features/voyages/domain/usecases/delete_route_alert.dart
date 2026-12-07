import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class DeleteRouteAlert {
  const DeleteRouteAlert(this._r);

  final VoyagesRepository _r;

  Future<void> call(String id) => _r.deleteAlert(id);
}
