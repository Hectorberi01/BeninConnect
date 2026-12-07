/// Fichier de l'appareil à envoyer dans une discussion.
class OutgoingFile {
  const OutgoingFile({required this.path, required this.name, required this.mimeType, this.durationMs});

  final String path;
  final String name;
  final String mimeType;

  /// Messages vocaux.
  final int? durationMs;
}
