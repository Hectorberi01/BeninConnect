import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';

/// Limites d'une vidéo de publication (mêmes que le serveur).
abstract final class VideoRules {
  static const maxSeconds = 60;
  static const maxBytes = 60 * 1024 * 1024;

  /// Lève une AppException si la vidéo dépasse les limites.
  static void check(LocalVideo video) {
    if (video.durationMs > (maxSeconds + 1) * 1000) {
      throw const AppException('Vidéo trop longue : choisissez une vidéo de $maxSeconds secondes au plus.');
    }
    if (video.sizeBytes > maxBytes) {
      throw const AppException('Vidéo trop lourde : elle dépasse 60 Mo. Choisissez une vidéo plus courte.');
    }
  }
}
