import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/presentation/controllers/chat_realtime_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_patcher.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final conversationsControllerProvider =
    NotifierProvider<ConversationsController, ConversationsState>(ConversationsController.new);

/// Total des messages non lus (badge de l'onglet Messages).
final unreadMessagesProvider = Provider<int>(
  (ref) => ref.watch(conversationsControllerProvider.select((s) => s.unreadTotal)),
);

/// Mes discussions, chargées à la connexion et tenues à jour par le temps réel.
class ConversationsController extends Notifier<ConversationsState> {
  @override
  ConversationsState build() {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));
    if (userId == null) return const ConversationsState();
    ref.watch(chatRealtimeControllerProvider);
    final events = ref.watch(chatRealtimeRepositoryProvider).events.listen(_onEvent);
    ref.onDispose(events.cancel);
    Future.microtask(load);
    return const ConversationsState();
  }

  String? get _me => ref.read(currentUserProvider)?.id;

  /// Renvoie un message si le rechargement échoue alors que la liste est affichée.
  Future<String?> load() async {
    try {
      final items = await ref.read(getConversationsProvider)();
      if (ref.mounted) state = state.copyWith(status: LoadStatus.ready, items: items);
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.status != LoadStatus.ready) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  void setOpen(String? conversationId) => state = state.copyWith(openConversationId: () => conversationId);

  /// Discussion lue (page ouverte).
  void markRead(String conversationId) => state = state.copyWith(
        items: [for (final s in state.items) s.id == conversationId ? s.copyWith(unreadCount: 0) : s],
      );

  /// Renvoie le message d'erreur éventuel.
  Future<String?> remove(String conversationId) async {
    final previous = state.items;
    state = state.copyWith(items: [for (final s in previous) if (s.id != conversationId) s]);
    try {
      await ref.read(deleteConversationProvider)(conversationId);
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(items: previous);
      return AppException.messageOf(error);
    }
  }

  void _onEvent(ChatEvent event) {
    final me = _me;
    if (me == null) return;
    final patched = ConversationsPatcher.apply(
      state.items,
      event,
      me: me,
      openConversationId: state.openConversationId,
    );
    if (patched == null) {
      unawaited(load());
    } else {
      state = state.copyWith(items: patched);
    }
  }
}
