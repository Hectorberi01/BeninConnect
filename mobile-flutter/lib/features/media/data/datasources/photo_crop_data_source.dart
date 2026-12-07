import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';

/// Recadrage natif (uCrop sur Android, TOCropViewController sur iOS).
class PhotoCropDataSource {
  PhotoCropDataSource([ImageCropper? cropper]) : _cropper = cropper ?? ImageCropper();

  final ImageCropper _cropper;

  static const _brand = Color(0xFF087F5B);

  /// Null si annulé. Recadrage indisponible : photo d'origine.
  Future<LocalPhoto?> crop(LocalPhoto photo, PhotoFrame frame) async {
    try {
      final file = await _cropper.cropImage(
        sourcePath: photo.path,
        aspectRatio: CropAspectRatio(ratioX: frame.width.toDouble(), ratioY: frame.height.toDouble()),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 80,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Recadrer',
            toolbarColor: const Color(0xFFFFFFFF),
            toolbarWidgetColor: const Color(0xFF0F172A),
            activeControlsWidgetColor: _brand,
            statusBarLight: true,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(
            title: 'Recadrer',
            doneButtonTitle: 'Valider',
            cancelButtonTitle: 'Annuler',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
      if (file == null) return null;
      return LocalPhoto(path: file.path, fileName: 'photo.jpg', mimeType: 'image/jpeg');
    } on PlatformException {
      return photo;
    } on MissingPluginException {
      return photo;
    }
  }
}
