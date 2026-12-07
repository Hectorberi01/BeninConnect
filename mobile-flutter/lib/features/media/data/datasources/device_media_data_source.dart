import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_compress/video_compress.dart';

/// Galerie, appareil photo et compression vidéo du téléphone.
class DeviceMediaDataSource {
  DeviceMediaDataSource([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  // JPEG compressé : envoi plus rapide (limite serveur 10 Mo).
  static const _imageQuality = 70;
  static const _maxDimension = 2048.0;

  Future<List<LocalPhoto>> pickPhotos(int limit) => _guard(() async {
        final files = limit == 1
            ? [?await _picker.pickImage(source: ImageSource.gallery, imageQuality: _imageQuality, maxWidth: _maxDimension, maxHeight: _maxDimension, requestFullMetadata: false)]
            : await _picker.pickMultiImage(limit: limit, imageQuality: _imageQuality, maxWidth: _maxDimension, maxHeight: _maxDimension, requestFullMetadata: false);
        return files.take(limit).map(_photo).toList();
      });

  Future<LocalPhoto?> takePhoto() => _guard(() async {
        final file = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: _imageQuality,
          maxWidth: _maxDimension,
          maxHeight: _maxDimension,
          requestFullMetadata: false,
        );
        return file == null ? null : _photo(file);
      });

  Future<LocalVideo?> pickVideo(CaptureSource source, {required Duration maxDuration}) => _guard(() async {
        final file = await _picker.pickVideo(
          source: source == CaptureSource.camera ? ImageSource.camera : ImageSource.gallery,
          maxDuration: maxDuration,
        );
        if (file == null) return null;
        // 720p H.264 : fichier plus léger et lisible partout.
        final compressed = await VideoCompress.compressVideo(file.path, quality: VideoQuality.Res1280x720Quality);
        final path = compressed?.path ?? file.path;
        final info = compressed ?? await VideoCompress.getMediaInfo(path);
        final durationMs = (info.duration ?? 0).round();
        final thumbnail = await _thumbnail(path, durationMs);
        return LocalVideo(
          path: path,
          durationMs: durationMs,
          sizeBytes: info.filesize ?? await file.length(),
          thumbnailPath: thumbnail,
        );
      });

  // Miniature facultative : la vidéo s'envoie sans elle.
  Future<String?> _thumbnail(String path, int durationMs) async {
    try {
      final file = await VideoCompress.getFileThumbnail(
        path,
        quality: 70,
        position: durationMs > 0 ? (durationMs / 2).clamp(0, 500).round() : -1,
      );
      return file.path;
    } catch (_) {
      return null;
    }
  }

  LocalPhoto _photo(XFile file) {
    final name = file.name.isEmpty ? 'photo.jpg' : file.name;
    final extension = name.split('.').last.toLowerCase();
    return LocalPhoto(
      path: file.path,
      fileName: name,
      mimeType: file.mimeType ?? (extension == 'png' ? 'image/png' : 'image/jpeg'),
    );
  }

  // Autorisation refusée : message expliquant comment l'accorder.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      if (error.code.contains('camera')) {
        throw const AppException(
          "Accès à l'appareil photo refusé. Autorisez BéninConnect dans les Réglages de votre téléphone.",
        );
      }
      if (error.code.contains('access_denied') || error.code.contains('photo')) {
        throw const AppException('Accès aux photos refusé. Autorisez BéninConnect dans les Réglages de votre téléphone.');
      }
      throw AppException(error.message ?? 'Le fichier est illisible.');
    }
  }
}
