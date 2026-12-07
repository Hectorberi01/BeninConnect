import 'package:beninconnect/core/errors/app_exception.dart';

/// Réponse 421 : le compte est un compte de revue, servi par une autre API.
class ReviewRedirectException extends AppException {
  const ReviewRedirectException(this.url, super.message) : super(statusCode: 421);

  /// Adresse de l'API de revue, sans « / » final.
  final String url;
}
