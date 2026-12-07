/// Photo modifiable directement depuis le profil.
enum ProfileImageKind {
  avatar('Photo de profil', 'Photo de profil mise à jour.'),
  cover('Photo de couverture', 'Couverture mise à jour.');

  const ProfileImageKind(this.title, this.successMessage);

  final String title;
  final String successMessage;
}

/// Choix de la feuille « Photo de profil / de couverture » ; presets : couvertures proposées.
enum ProfileImageAction { view, library, camera, presets, remove }
