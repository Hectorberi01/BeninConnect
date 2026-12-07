import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Demandes reçues (true) ou envoyées (false).
final serviceRequestsProvider = FutureProvider.autoDispose.family<List<ServiceRequestItem>, bool>(
  (ref, asProvider) => ref.watch(getServiceRequestsProvider)(asProvider: asProvider),
);
