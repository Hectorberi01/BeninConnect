/// Enregistrement d'un message vocal en cours.
class VoiceRecordingState {
  const VoiceRecordingState({this.isRecording = false, this.elapsed = Duration.zero});

  final bool isRecording;
  final Duration elapsed;
}
