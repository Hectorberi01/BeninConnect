/// Vidéo de l'appareil, compressée en 720p, avec sa miniature.
class LocalVideo {
  const LocalVideo({
    required this.path,
    required this.durationMs,
    required this.sizeBytes,
    this.thumbnailPath,
  });

  final String path;
  final int durationMs;
  final int sizeBytes;
  final String? thumbnailPath;
}
