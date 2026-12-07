import 'package:beninconnect/features/media/data/datasources/media_remote_data_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/repositories/media_upload_repository.dart';

class MediaUploadRepositoryImpl implements MediaUploadRepository {
  MediaUploadRepositoryImpl(this._remote);

  final MediaRemoteDataSource _remote;

  @override
  Future<String> uploadImage(LocalPhoto photo) => _remote.uploadImage(photo);

  @override
  Future<String> uploadVideo(LocalVideo video, {void Function(double ratio)? onProgress}) =>
      _remote.uploadVideo(video, onProgress: onProgress);
}
