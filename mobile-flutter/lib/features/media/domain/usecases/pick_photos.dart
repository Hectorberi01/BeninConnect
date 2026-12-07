import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';

class PickPhotos {
  const PickPhotos(this._repository);

  final MediaPickerRepository _repository;

  Future<List<LocalPhoto>> call({required int limit}) =>
      limit <= 0 ? Future.value(const []) : _repository.pickPhotos(limit: limit);
}
