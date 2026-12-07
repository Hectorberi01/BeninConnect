import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_video.dart';
import 'package:beninconnect/features/media/domain/entities/video_rules.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';

/// Vidéo vérifiée (60 s et 60 Mo au plus).
class PickVideo {
  const PickVideo(this._repository);

  final MediaPickerRepository _repository;

  Future<LocalVideo?> call(CaptureSource source) async {
    final video = await _repository.pickVideo(source);
    if (video != null) VideoRules.check(video);
    return video;
  }
}
