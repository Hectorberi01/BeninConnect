import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';

/// Envoi des fichiers ; renvoie le chemin à enregistrer (uploads/…).
abstract interface class MediaUploadRepository {
  Future<String> uploadImage(LocalPhoto photo);

  /// onProgress reçoit 0 à 1.
  Future<String> uploadVideo(LocalVideo video, {void Function(double ratio)? onProgress});
}
