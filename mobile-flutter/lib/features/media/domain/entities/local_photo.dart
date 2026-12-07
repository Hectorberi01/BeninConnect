/// Photo de l'appareil, pas encore envoyée.
class LocalPhoto {
  const LocalPhoto({required this.path, required this.mimeType, required this.fileName});

  final String path;
  final String mimeType;
  final String fileName;
}
