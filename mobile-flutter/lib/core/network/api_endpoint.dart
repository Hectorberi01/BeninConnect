import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/network/review_api.dart';

/// Adresse de l'API en cours : API_URL (production par défaut), ou API de revue d'un compte Apple / Google.
/// Instance unique : lue par Dio, les médias et le temps réel.
class ApiEndpoint {
  /// Tests : une adresse indépendante de l'application.
  ApiEndpoint();

  static final instance = ApiEndpoint();

  ReviewApi? _review;

  ReviewApi? get review => _review;

  bool get isReview => _review != null;

  String get baseUrl => _review?.url ?? AppConfig.apiUrl;

  /// Bascule vers l'API de revue, ou revient à l'API normale avec null.
  void useReview(ReviewApi? value) => _review = value;
}
