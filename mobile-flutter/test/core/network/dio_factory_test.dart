import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/dio_factory.dart';
import 'package:beninconnect/core/network/session_expired_events.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("l'adresse de l'API et le chemin sont séparés par un /", () {
    final dio = DioFactory.create(
      baseUrl: 'https://api.monbenin.com',
      tokenHolder: AuthTokenHolder(),
      sessionExpiredEvents: SessionExpiredEvents(),
    );
    final uri = RequestOptions(baseUrl: dio.options.baseUrl, path: 'api/auth/login').uri;

    expect(uri.toString(), 'https://api.monbenin.com/api/auth/login');
  });
}
