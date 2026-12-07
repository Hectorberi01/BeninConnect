import 'package:beninconnect/core/errors/review_redirect_exception.dart';
import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/api_error_mapper.dart';
import 'package:beninconnect/core/network/endpoint_interceptor.dart';
import 'package:beninconnect/core/network/review_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _response(int status, Object? data) {
  final options = RequestOptions(path: 'api/auth/login');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

class _Handler extends RequestInterceptorHandler {
  RequestOptions? passed;

  @override
  void next(RequestOptions requestOptions) => passed = requestOptions;
}

void main() {
  test('421 avec adresse https : redirection vers l’API de revue', () {
    final error = ApiErrorMapper.map(
      _response(421, {'detail': 'Compte de revue', 'redirect': 'https://review-api.monbenin.com/'}),
    );
    expect(error, isA<ReviewRedirectException>());
    expect((error as ReviewRedirectException).url, 'https://review-api.monbenin.com');
    expect(error.message, 'Compte de revue');
  });

  test('421 sans adresse valide : erreur ordinaire', () {
    expect(ApiErrorMapper.map(_response(421, {'detail': 'Non'})), isNot(isA<ReviewRedirectException>()));
    expect(
      ApiErrorMapper.map(_response(421, {'redirect': 'ftp://exemple'})),
      isNot(isA<ReviewRedirectException>()),
    );
  });

  test('chaque requête part vers l’API en cours', () {
    final endpoint = ApiEndpoint();
    final interceptor = EndpointInterceptor(endpoint);
    final handler = _Handler();

    endpoint.useReview(const ReviewApi(url: 'https://review-api.monbenin.com', email: 'r@x.fr'));
    interceptor.onRequest(RequestOptions(path: 'api/posts'), handler);
    expect(handler.passed?.baseUrl, 'https://review-api.monbenin.com/');

    endpoint.useReview(null);
    interceptor.onRequest(RequestOptions(path: 'api/posts'), handler);
    expect(handler.passed?.baseUrl, endsWith('/'));
    expect(handler.passed?.baseUrl, isNot(contains('review')));
  });
}
