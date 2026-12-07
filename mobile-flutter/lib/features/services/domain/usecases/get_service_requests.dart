import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetServiceRequests {
  const GetServiceRequests(this._r);

  final ServicesRepository _r;

  Future<List<ServiceRequestItem>> call({required bool asProvider}) => _r.getRequests(asProvider: asProvider);
}
