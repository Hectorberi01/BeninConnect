/// Erreur métier au message lisible, affiché tel quel à l'utilisateur.
class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  static const unexpectedMessage =
      'Une erreur inattendue est survenue. Réessayez.';

  /// Jeton refusé (expiré, compte supprimé).
  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  /// Message à afficher pour n'importe quelle erreur.
  static String messageOf(Object error) =>
      error is AppException ? error.message : unexpectedMessage;

  @override
  String toString() => message;
}
