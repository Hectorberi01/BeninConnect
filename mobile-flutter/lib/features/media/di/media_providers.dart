import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/media/data/datasources/device_media_data_source.dart';
import 'package:beninconnect/features/media/data/datasources/media_remote_data_source.dart';
import 'package:beninconnect/features/media/data/datasources/photo_crop_data_source.dart';
import 'package:beninconnect/features/media/data/repositories/media_picker_repository_impl.dart';
import 'package:beninconnect/features/media/data/repositories/media_upload_repository_impl.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';
import 'package:beninconnect/features/media/domain/repositories/media_upload_repository.dart';
import 'package:beninconnect/features/media/domain/usecases/pick_and_upload_photo.dart';
import 'package:beninconnect/features/media/domain/usecases/pick_framed_photo.dart';
import 'package:beninconnect/features/media/domain/usecases/pick_photos.dart';
import 'package:beninconnect/features/media/domain/usecases/pick_video.dart';
import 'package:beninconnect/features/media/domain/usecases/take_photo.dart';
import 'package:beninconnect/features/media/domain/usecases/upload_image.dart';
import 'package:beninconnect/features/media/domain/usecases/upload_video.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mediaPickerRepositoryProvider = Provider<MediaPickerRepository>(
  (ref) => MediaPickerRepositoryImpl(DeviceMediaDataSource(), PhotoCropDataSource()),
);

final mediaUploadRepositoryProvider = Provider<MediaUploadRepository>(
  (ref) => MediaUploadRepositoryImpl(MediaRemoteDataSource(ref.watch(apiClientProvider))),
);

final pickPhotosProvider = Provider((ref) => PickPhotos(ref.watch(mediaPickerRepositoryProvider)));
final takePhotoProvider = Provider((ref) => TakePhoto(ref.watch(mediaPickerRepositoryProvider)));
final pickFramedPhotoProvider = Provider((ref) => PickFramedPhoto(ref.watch(mediaPickerRepositoryProvider)));
final pickVideoProvider = Provider((ref) => PickVideo(ref.watch(mediaPickerRepositoryProvider)));
final uploadImageProvider = Provider((ref) => UploadImage(ref.watch(mediaUploadRepositoryProvider)));
final uploadVideoProvider = Provider((ref) => UploadVideo(ref.watch(mediaUploadRepositoryProvider)));
final pickAndUploadPhotoProvider = Provider(
  (ref) => PickAndUploadPhoto(ref.watch(mediaPickerRepositoryProvider), ref.watch(mediaUploadRepositoryProvider)),
);
