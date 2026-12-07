import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';
import 'package:beninconnect/features/media/domain/repositories/media_upload_repository.dart';

/// Une photo (galerie ou caméra) recadrée puis envoyée au serveur ; null si annulé.
class PickAndUploadPhoto {
  const PickAndUploadPhoto(this._picker, this._upload);

  final MediaPickerRepository _picker;
  final MediaUploadRepository _upload;

  /// onPicked : la photo est prête, l'envoi commence (afficher un indicateur).
  Future<String?> call(CaptureSource source, PhotoFrame frame, {void Function()? onPicked}) async {
    final photo = await _picker.pickFramedPhoto(source, frame);
    if (photo == null) return null;
    onPicked?.call();
    return _upload.uploadImage(photo);
  }
}
