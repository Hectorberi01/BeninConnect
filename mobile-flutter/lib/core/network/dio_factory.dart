import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/auth_interceptor.dart';
import 'package:beninconnect/core/network/endpoint_interceptor.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/session_expired_events.dart';
import 'package:dio/dio.dart';

/// Construit le client Dio de l'API BéninConnect.
abstract final class DioFactory {
  static Dio create({
    required String baseUrl,
    required AuthTokenHolder tokenHolder,
    required SessionExpiredEvents sessionExpiredEvents,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: withTrailingSlash(baseUrl),
        connectTimeout: AppConfig.requestTimeout,
        sendTimeout: AppConfig.requestTimeout,
        receiveTimeout: AppConfig.requestTimeout,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          // ngrok gratuit : évite la page d'avertissement HTML.
          'ngrok-skip-browser-warning': '1',
        },
      ),
    );
    dio.interceptors
      ..add(EndpointInterceptor(ApiEndpoint.instance))
      ..add(AuthInterceptor(tokenHolder, sessionExpiredEvents));
    return dio;
  }

  /// Dio colle baseUrl et chemin sans séparateur : le « / » final est OBLIGATOIRE.
  static String withTrailingSlash(String url) => url.endsWith('/') ? url : '$url/';
}
