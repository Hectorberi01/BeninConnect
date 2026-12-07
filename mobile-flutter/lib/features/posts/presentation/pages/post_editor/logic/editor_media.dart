import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';

/// Photo du carrousel : déjà envoyée ou choisie sur l'appareil.
sealed class EditorPhoto {
  const EditorPhoto();

  /// Chemin affichable (uploads/… ou fichier local).
  String get displayPath;
}

class RemotePhoto extends EditorPhoto {
  const RemotePhoto(this.path);
  final String path;

  @override
  String get displayPath => path;
}

class DevicePhoto extends EditorPhoto {
  const DevicePhoto(this.photo);
  final LocalPhoto photo;

  @override
  String get displayPath => photo.path;
}

/// Vidéo : déjà envoyée (modification) ou choisie sur l'appareil.
sealed class EditorVideo {
  const EditorVideo();

  String? get thumbnailPath;
}

class RemoteVideo extends EditorVideo {
  const RemoteVideo({required this.path, required this.thumbnailPath});
  final String path;

  @override
  final String? thumbnailPath;
}

class DeviceVideo extends EditorVideo {
  const DeviceVideo(this.video);
  final LocalVideo video;

  @override
  String? get thumbnailPath => video.thumbnailPath;
}
