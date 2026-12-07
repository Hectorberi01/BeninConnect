import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

/// Photos et vidéos de l'appareil. Liste vide ou null : choix annulé.
abstract interface class MediaPickerRepository {
  Future<List<LocalPhoto>> pickPhotos({required int limit});

  Future<LocalPhoto?> takePhoto();

  /// Une photo recadrée au format demandé.
  Future<LocalPhoto?> pickFramedPhoto(CaptureSource source, PhotoFrame frame);

  /// Vidéo compressée en 720p, avec miniature.
  Future<LocalVideo?> pickVideo(CaptureSource source);
}
