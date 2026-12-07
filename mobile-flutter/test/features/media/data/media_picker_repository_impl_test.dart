import 'package:beninconnect/features/media/data/datasources/device_media_data_source.dart';
import 'package:beninconnect/features/media/data/datasources/photo_crop_data_source.dart';
import 'package:beninconnect/features/media/data/repositories/media_picker_repository_impl.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDevice extends Mock implements DeviceMediaDataSource {}

class _MockCrop extends Mock implements PhotoCropDataSource {}

const _photo = LocalPhoto(path: '/tmp/a.jpg', mimeType: 'image/jpeg', fileName: 'a.jpg');
const _cropped = LocalPhoto(path: '/tmp/b.jpg', mimeType: 'image/jpeg', fileName: 'photo.jpg');

void main() {
  late _MockDevice device;
  late _MockCrop crop;
  late MediaPickerRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(_photo);
    registerFallbackValue(PhotoFrame.square);
  });

  setUp(() {
    device = _MockDevice();
    crop = _MockCrop();
    repository = MediaPickerRepositoryImpl(device, crop);
  });

  test('photo de la galerie recadrée au format demandé', () async {
    when(() => device.pickPhotos(1)).thenAnswer((_) async => [_photo]);
    when(() => crop.crop(_photo, PhotoFrame.wide)).thenAnswer((_) async => _cropped);

    final result = await repository.pickFramedPhoto(CaptureSource.library, PhotoFrame.wide);

    expect(result, same(_cropped));
  });

  test('prise de vue annulée : pas de recadrage', () async {
    when(() => device.takePhoto()).thenAnswer((_) async => null);

    expect(await repository.pickFramedPhoto(CaptureSource.camera, PhotoFrame.square), isNull);
    verifyNever(() => crop.crop(any(), any()));
  });

  test('recadrage annulé : rien n’est renvoyé', () async {
    when(() => device.takePhoto()).thenAnswer((_) async => _photo);
    when(() => crop.crop(_photo, PhotoFrame.square)).thenAnswer((_) async => null);

    expect(await repository.pickFramedPhoto(CaptureSource.camera, PhotoFrame.square), isNull);
  });
}
