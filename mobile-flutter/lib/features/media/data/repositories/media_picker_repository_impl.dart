import 'package:beninconnect/features/media/data/datasources/device_media_data_source.dart';
import 'package:beninconnect/features/media/data/datasources/photo_crop_data_source.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';
import 'package:beninconnect/features/media/domain/entities/video_rules.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';

class MediaPickerRepositoryImpl implements MediaPickerRepository {
  MediaPickerRepositoryImpl(this._device, this._crop);

  final DeviceMediaDataSource _device;
  final PhotoCropDataSource _crop;

  @override
  Future<List<LocalPhoto>> pickPhotos({required int limit}) => _device.pickPhotos(limit);

  @override
  Future<LocalPhoto?> takePhoto() => _device.takePhoto();

  @override
  Future<LocalPhoto?> pickFramedPhoto(CaptureSource source, PhotoFrame frame) async {
    final photo = source == CaptureSource.camera ? await _device.takePhoto() : (await _device.pickPhotos(1)).firstOrNull;
    return photo == null ? null : _crop.crop(photo, frame);
  }

  @override
  Future<LocalVideo?> pickVideo(CaptureSource source) =>
      _device.pickVideo(source, maxDuration: const Duration(seconds: VideoRules.maxSeconds));
}
