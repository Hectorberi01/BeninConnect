import 'package:beninconnect/features/services/domain/entities/offering_input.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// id null : nouvelle offre.
class SaveOffering {
  const SaveOffering(this._r);

  final ServicesRepository _r;

  Future<ServiceOffering> call(String? id, OfferingInput input) => _r.saveOffering(id, input);
}
