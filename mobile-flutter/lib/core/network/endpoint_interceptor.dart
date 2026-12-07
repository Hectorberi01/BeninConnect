import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:dio/dio.dart';

/// Envoie chaque requête à l'API en cours (normale ou de revue).
class EndpointInterceptor extends Interceptor {
  EndpointInterceptor(this._endpoint);

  final ApiEndpoint _endpoint;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final base = _endpoint.baseUrl;
    // Dio colle baseUrl et chemin sans séparateur : le « / » final est OBLIGATOIRE.
    options.baseUrl = base.endsWith('/') ? base : '$base/';
    handler.next(options);
  }
}
