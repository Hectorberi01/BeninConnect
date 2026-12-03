/// Jeton JWT de la session en cours, lu par l'intercepteur HTTP.
class AuthTokenHolder {
  String? token;

  bool get hasToken => token != null;
}
