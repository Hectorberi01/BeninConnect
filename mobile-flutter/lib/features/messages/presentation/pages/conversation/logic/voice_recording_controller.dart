import 'dart:async';

import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/voice_recording_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final voiceRecordingControllerProvider =
    NotifierProvider.autoDispose<VoiceRecordingController, VoiceRecordingState>(VoiceRecordingController.new);

/// Message vocal : démarrage, durée affichée, arrêt automatique à 5 minutes.
class VoiceRecordingController extends Notifier<VoiceRecordingState> {
  Timer? _ticker;
  DateTime? _startedAt;
  void Function(OutgoingFile file)? _onAutoStop;

  @override
  VoiceRecordingState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const VoiceRecordingState();
  }

  /// Faux si l'accès au micro est refusé.
  Future<bool> start({required void Function(OutgoingFile file) onAutoStop}) async {
    if (state.isRecording) return true;
    if (!await ref.read(voiceRecorderRepositoryProvider).start()) return false;
    _onAutoStop = onAutoStop;
    _startedAt = DateTime.now();
    state = const VoiceRecordingState(isRecording: true);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    return true;
  }

  void _tick() {
    final elapsed = DateTime.now().difference(_startedAt!);
    if (elapsed >= MessageRules.maxVoice) {
      final onAutoStop = _onAutoStop;
      stop().then((file) => file == null ? null : onAutoStop?.call(file));
      return;
    }
    state = VoiceRecordingState(isRecording: true, elapsed: elapsed);
  }

  /// Fichier à envoyer ; null s'il est trop court.
  Future<OutgoingFile?> stop() async {
    if (!state.isRecording) return null;
    final elapsed = DateTime.now().difference(_startedAt!);
    _reset();
    return ref.read(voiceRecorderRepositoryProvider).stop(elapsed);
  }

  Future<void> cancel() async {
    if (!state.isRecording) return;
    _reset();
    await ref.read(voiceRecorderRepositoryProvider).cancel();
  }

  void _reset() {
    _ticker?.cancel();
    _ticker = null;
    _onAutoStop = null;
    state = const VoiceRecordingState();
  }
}
