/// Bouton posé sur une bannière.
class BannerAction {
  const BannerAction({required this.label, required this.icon, required this.target});

  final String label;

  /// Nom d'icône Material Community choisi dans la console.
  final String icon;

  /// Écran (« voyages.publish ») ou lien https.
  final String target;
}
