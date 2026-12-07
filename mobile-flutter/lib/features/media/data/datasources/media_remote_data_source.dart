import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:dio/dio.dart';

/// Envoi des photos (api/media) et vidéos (api/media/video).
class MediaRemoteDataSource {
  MediaRemoteDataSource(this._api);

  final ApiClient _api;

  // Réseau mobile lent : délais plus longs que les autres requêtes.
  static const _imageTimeout = Duration(seconds: 90);
  static const _videoTimeout = Duration(minutes: 10);

  Future<String> uploadImage(LocalPhoto photo) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        photo.path,
        filename: photo.fileName,
        contentType: DioMediaType.parse(photo.mimeType),
      ),
    });
    return _path(await _api.upload('api/media', form, timeout: _imageTimeout));
  }

  Future<String> uploadVideo(LocalVideo video, {void Function(double ratio)? onProgress}) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        video.path,
        filename: 'video.mp4',
        contentType: DioMediaType.parse('video/mp4'),
      ),
    });
    return _path(
      await _api.upload(
        'api/media/video',
        form,
        timeout: _videoTimeout,
        onProgress: onProgress,
      ),
    );
  }

  String _path(Object? json) => (json! as Map<String, Object?>)['path']! as String;
}
