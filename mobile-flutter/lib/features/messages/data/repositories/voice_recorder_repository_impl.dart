import 'dart:io';

import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/repositories/voice_recorder_repository.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecorderRepositoryImpl implements VoiceRecorderRepository {
  final _recorder = AudioRecorder();

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/message-vocal-${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    return true;
  }

  @override
  Future<OutgoingFile?> stop(Duration elapsed) async {
    final path = await _recorder.stop();
    if (path == null) return null;
    if (elapsed < MessageRules.minVoice) {
      await File(path).delete().catchError((_) => File(path));
      return null;
    }
    return OutgoingFile(
      path: path,
      name: path.split('/').last,
      mimeType: 'audio/mp4',
      durationMs: elapsed.inMilliseconds,
    );
  }

  @override
  Future<void> cancel() => _recorder.cancel();

  @override
  Future<void> dispose() => _recorder.dispose();
}
