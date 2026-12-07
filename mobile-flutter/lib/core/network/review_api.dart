/// Compte de revue Apple / Google : API de revue suivie jusqu'à la déconnexion.
class ReviewApi {
  const ReviewApi({required this.url, required this.email});

  final String url;

  /// Email du compte (en minuscules) : un autre email revient à l'API normale.
  final String email;

  Map<String, Object?> toJson() => {'url': url, 'email': email};

  static ReviewApi? fromJson(Object? json) {
    if (json is! Map) return null;
    final url = json['url'];
    final email = json['email'];
    return url is String && email is String ? ReviewApi(url: url, email: email) : null;
  }
}
