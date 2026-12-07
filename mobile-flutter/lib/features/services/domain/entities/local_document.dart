/// Justificatif de l'appareil à envoyer (photo ou PDF).
class LocalDocument {
  const LocalDocument({required this.path, required this.name, required this.mimeType});

  final String path;
  final String name;
  final String mimeType;
}
