import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/session_expired_events.dart';
import 'package:dio/dio.dart';

/// Ajoute le jeton Bearer et signale l'expiration de session.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenHolder, this._sessionExpiredEvents);

  final AuthTokenHolder _tokenHolder;
  final SessionExpiredEvents _sessionExpiredEvents;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenHolder.token;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sentToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && sentToken) {
      _sessionExpiredEvents.notify();
    }
    handler.next(err);
  }
}
