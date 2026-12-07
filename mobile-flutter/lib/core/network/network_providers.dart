import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/dio_factory.dart';
import 'package:beninconnect/core/network/session_expired_events.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authTokenHolderProvider = Provider<AuthTokenHolder>(
  (ref) => AuthTokenHolder(),
);

final sessionExpiredEventsProvider = Provider<SessionExpiredEvents>((ref) {
  final events = SessionExpiredEvents();
  ref.onDispose(events.dispose);
  return events;
});

final apiEndpointProvider = Provider<ApiEndpoint>((ref) => ApiEndpoint.instance);

final dioProvider = Provider<Dio>(
  (ref) => DioFactory.create(
    baseUrl: AppConfig.apiUrl,
    tokenHolder: ref.watch(authTokenHolderProvider),
    sessionExpiredEvents: ref.watch(sessionExpiredEventsProvider),
  ),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);
