import 'package:beninconnect/core/network/api_error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Client HTTP de l'API : renvoie le JSON décodé, lève une AppException en cas d'erreur.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, Object?>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? body}) =>
      _send(() => _dio.post<dynamic>(path, data: body ?? const <String, Object?>{}));

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() => _dio.put<dynamic>(path, data: body));

  /// Envoi multipart ; onProgress reçoit 0 à 1.
  Future<dynamic> upload(
    String path,
    FormData form, {
    required Duration timeout,
    void Function(double ratio)? onProgress,
  }) =>
      _send(
        () => _dio.post<dynamic>(
          path,
          data: form,
          options: Options(sendTimeout: timeout, receiveTimeout: timeout),
          onSendProgress: onProgress == null ? null : (sent, total) => total > 0 ? onProgress(sent / total) : null,
        ),
      );

  Future<dynamic> delete(String path) =>
      _send(() => _dio.delete<dynamic>(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (error) {
      if (kDebugMode) {
        debugPrint('[api] ${error.requestOptions.method} ${error.requestOptions.uri} → ${error.type} ${error.message ?? ''}');
      }
      throw ApiErrorMapper.map(error);
    }
  }
}
