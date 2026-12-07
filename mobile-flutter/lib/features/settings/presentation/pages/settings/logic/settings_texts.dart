/// Textes d'information des paramètres.
abstract final class SettingsTexts {
  static const dataTitle = 'Vos données';
  static const data = 'Vos réglages sont enregistrés sur cet appareil. '
      'Les contenus publiés sont envoyés au serveur BéninConnect.';

  static const aboutTitle = 'À propos de BéninConnect';
  static String about(String version) =>
      'BéninConnect Community — la communauté de la diaspora béninoise (version $version).\n\n'
      'Icônes : Material Icons (Apache 2.0). Police : Inter (SIL OFL).';
}
