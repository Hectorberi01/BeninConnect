import 'package:beninconnect/features/services/domain/entities/request_action.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class RespondServiceRequest {
  const RespondServiceRequest(this._r);

  final ServicesRepository _r;

  Future<ServiceRequestItem> call(String id, RequestAction action, {String? reason}) =>
      _r.respond(id, action, reason: reason);
}
