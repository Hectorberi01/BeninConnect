import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/logic/service_requests_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Envoi de la demande ; renvoie la demande créée ou un message d'erreur.
abstract final class QuoteSender {
  static Future<({ServiceRequestItem? request, String? error})> send(WidgetRef ref, NewServiceRequest request) async {
    try {
      final created = await ref.read(createServiceRequestProvider)(request);
      ref.invalidate(serviceRequestsProvider(false));
      return (request: created, error: null);
    } catch (error) {
      return (request: null, error: AppException.messageOf(error));
    }
  }
}
