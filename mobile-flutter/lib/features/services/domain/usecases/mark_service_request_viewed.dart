import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Le prestataire ouvre la demande : elle passe en « vue ».
class MarkServiceRequestViewed {
  const MarkServiceRequestViewed(this._r);

  final ServicesRepository _r;

  Future<ServiceRequestItem> call(String id) => _r.getRequest(id);
}
