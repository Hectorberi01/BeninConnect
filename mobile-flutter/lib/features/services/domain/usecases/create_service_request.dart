import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Le message part dans la messagerie.
class CreateServiceRequest {
  const CreateServiceRequest(this._r);

  final ServicesRepository _r;

  Future<ServiceRequestItem> call(NewServiceRequest request) => _r.createRequest(request);
}
