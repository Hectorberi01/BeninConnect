import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/repositories/media_upload_repository.dart';

class UploadImage {
  const UploadImage(this._repository);

  final MediaUploadRepository _repository;

  Future<String> call(LocalPhoto photo) => _repository.uploadImage(photo);
}
