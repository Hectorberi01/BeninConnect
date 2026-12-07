import 'dart:async';

import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final typingControllerProvider = NotifierProvider<TypingController, Set<String>>(TypingController.new);

/// L'autre membre écrit dans cette discussion.
final isTypingProvider = Provider.family<bool, String>(
  (ref, conversationId) => ref.watch(typingControllerProvider.select((ids) => ids.contains(conversationId))),
);

/// « En train d'écrire… » : discussions où l'autre membre écrit (4 s après son dernier signal).
class TypingController extends Notifier<Set<String>> {
  static const _display = Duration(seconds: 4);
  static const _sendEvery = Duration(seconds: 3);

  final _timers = <String, Timer>{};
  final _lastSent = <String, DateTime>{};

  @override
  Set<String> build() {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));
    ref.onDispose(() {
      for (final t in _timers.values) {
        t.cancel();
      }
      _timers.clear();
    });
    if (userId == null) return const {};
    final events = ref.watch(chatRealtimeRepositoryProvider).events.listen((event) {
      switch (event) {
        case TypingStarted(:final conversationId, :final userId) when userId != ref.read(currentUserProvider)?.id:
          _show(conversationId);
        case MessageCreated(:final message):
          _hide(message.conversationId);
        default:
          break;
      }
    });
    ref.onDispose(events.cancel);
    return const {};
  }

  /// Signale ma saisie (au plus toutes les 3 s).
  void notifyTyping(String conversationId) {
    final now = DateTime.now();
    final last = _lastSent[conversationId];
    if (last != null && now.difference(last) < _sendEvery) return;
    _lastSent[conversationId] = now;
    ref.read(chatRealtimeRepositoryProvider).sendTyping(conversationId);
  }

  void _show(String conversationId) {
    _timers[conversationId]?.cancel();
    _timers[conversationId] = Timer(_display, () => _hide(conversationId));
    if (!state.contains(conversationId)) state = {...state, conversationId};
  }

  void _hide(String conversationId) {
    _timers.remove(conversationId)?.cancel();
    if (state.contains(conversationId)) state = {...state}..remove(conversationId);
  }
}
