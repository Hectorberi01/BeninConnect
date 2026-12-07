import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/repositories/media_upload_repository.dart';

class UploadVideo {
  const UploadVideo(this._repository);

  final MediaUploadRepository _repository;

  Future<String> call(LocalVideo video, {void Function(double ratio)? onProgress}) =>
      _repository.uploadVideo(video, onProgress: onProgress);
}
