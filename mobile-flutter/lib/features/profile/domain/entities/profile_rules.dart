/// Règles du profil (mêmes que le serveur).
abstract final class ProfileRules {
  static const maxBio = 300;
  static const maxInterests = 6;

  /// Centres d'intérêt proposés.
  static const interests = [
    'Entrepreneuriat', 'Tech & numérique', 'Cuisine béninoise', 'Musique', 'Football', 'Études',
    'Vie associative', 'Voyages', 'Patrimoine & culture', 'Mode', 'Littérature', 'Investissement',
    'Santé & bien-être', 'Photographie', 'Danse', 'Cinéma', 'Agriculture', 'Immobilier',
  ];
}
