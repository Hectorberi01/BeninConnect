import 'package:beninconnect/core/network/api_endpoint.dart';

/// Configuration de l'application.
abstract final class AppConfig {
  static const productionApiUrl = 'https://api.monbenin.com';
  static const siteUrl = 'https://monbenin.com';
  static const termsUrl = '$siteUrl/conditions/';
  static const privacyUrl = '$siteUrl/confidentialite/';

  /// Surcharge en développement : flutter run --dart-define=API_URL=http://192.168.1.10:5080
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: productionApiUrl,
  );

  static bool get isProduction => apiUrl == productionApiUrl;

  /// Code de vérification fixe des API de développement et de revue ; null en production (code reçu par email).
  static String? get demoVerificationCode => isProduction && !ApiEndpoint.instance.isReview ? null : '123456';

  static bool get hasDemoAccount => !isProduction;
  static const demoEmail = 'demo@beninconnect.test';
  static const demoPassword = 'Demo123!';

  /// Fiches des stores (même identifiant que l'app Expo, que la version Flutter remplace).
  static const iosStoreUrl = 'https://apps.apple.com/app/id6832112483';
  static const androidStoreUrl = 'https://play.google.com/store/apps/details?id=com.hbatech.beninconnect.rn';

  static const requestTimeout = Duration(seconds: 15);
  static const feedPageSize = 10;
}
