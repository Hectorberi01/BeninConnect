import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Lecture d'un message vocal (chargé au premier appui).
class VoicePlayer extends ChangeNotifier {
  VoicePlayer({required this.fallbackDuration});

  /// Durée annoncée par le serveur, avant le chargement.
  final Duration fallbackDuration;

  final _player = AudioPlayer();
  final _subscriptions = <StreamSubscription<Object?>>[];
  String? _loadedUrl;
  var _disposed = false;

  bool get isPlaying => _player.playing && _player.processingState != ProcessingState.completed;

  Duration get position => _player.position;

  Duration get duration => _player.duration ?? fallbackDuration;

  double get progress {
    final total = duration.inMilliseconds;
    return total <= 0 ? 0 : (position.inMilliseconds / total).clamp(0, 1);
  }

  Future<void> toggle(Future<String> Function() url) async {
    if (isPlaying) return _player.pause();
    final link = await url();
    if (_disposed) return;
    if (_loadedUrl != link) {
      // Lecture même en mode silencieux (iOS), sur le haut-parleur.
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      await _player.setUrl(link);
      _loadedUrl = link;
      _listen();
    }
    if (_player.processingState == ProcessingState.completed) await _player.seek(Duration.zero);
    unawaited(_player.play());
  }

  void _listen() {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions
      ..add(_player.positionStream.listen((_) => _notify()))
      ..add(_player.playerStateStream.listen((_) => _notify()));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
