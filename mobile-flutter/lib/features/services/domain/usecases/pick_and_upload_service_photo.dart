import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

/// Photo de profil prestataire (galerie ou caméra) recadrée puis envoyée ; null si annulé.
class PickAndUploadServicePhoto {
  const PickAndUploadServicePhoto(this._picker, this._r);

  final MediaPickerRepository _picker;
  final ServicesRepository _r;

  /// onPicked : l'envoi commence.
  Future<String?> call(CaptureSource source, {void Function()? onPicked}) async {
    final photo = await _picker.pickFramedPhoto(source, PhotoFrame.square);
    if (photo == null) return null;
    onPicked?.call();
    return _r.uploadImage(photo);
  }
}
