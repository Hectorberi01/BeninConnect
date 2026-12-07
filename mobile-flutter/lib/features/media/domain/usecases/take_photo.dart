import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';

class TakePhoto {
  const TakePhoto(this._repository);

  final MediaPickerRepository _repository;

  Future<LocalPhoto?> call() => _repository.takePhoto();
}
