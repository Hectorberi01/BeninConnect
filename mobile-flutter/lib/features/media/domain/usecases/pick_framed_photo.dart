import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';

/// Une photo (galerie ou caméra) recadrée ; null si annulé.
class PickFramedPhoto {
  const PickFramedPhoto(this._repository);

  final MediaPickerRepository _repository;

  Future<LocalPhoto?> call(CaptureSource source, PhotoFrame frame) => _repository.pickFramedPhoto(source, frame);
}
