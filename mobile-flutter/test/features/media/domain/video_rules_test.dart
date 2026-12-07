import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/entities/video_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LocalVideo video({int seconds = 30, int megabytes = 10}) =>
      LocalVideo(path: '/tmp/v.mp4', durationMs: seconds * 1000, sizeBytes: megabytes * 1024 * 1024);

  test('accepte une vidéo dans les limites (tolérance d’une seconde)', () {
    expect(() => VideoRules.check(video()), returnsNormally);
    expect(() => VideoRules.check(video(seconds: 61)), returnsNormally);
  });

  test('refuse une vidéo trop longue', () {
    expect(() => VideoRules.check(video(seconds: 62)), throwsA(isA<AppException>()));
  });

  test('refuse une vidéo trop lourde', () {
    expect(() => VideoRules.check(video(megabytes: 61)), throwsA(isA<AppException>()));
  });
}
