import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';

/// Met à jour la liste des discussions après un événement temps réel.
abstract final class ConversationsPatcher {
  /// Null : discussion inconnue, la liste doit être rechargée.
  static List<ConversationSummary>? apply(
    List<ConversationSummary> items,
    ChatEvent event, {
    required String me,
    String? openConversationId,
  }) {
    switch (event) {
      case MessageCreated(:final message):
        final index = items.indexWhere((s) => s.id == message.conversationId);
        if (index < 0) return null;
        final current = items[index];
        final unread = message.senderId != me && message.conversationId != openConversationId;
        final updated = current.copyWith(
          lastMessage: message,
          unreadCount: unread ? current.unreadCount + 1 : current.unreadCount,
        );
        return [updated, for (final (i, s) in items.indexed) if (i != index) s];
      case MessageUpdated(:final message):
        return [
          for (final s in items) s.lastMessage?.id == message.id ? s.copyWith(lastMessage: message) : s,
        ];
      case ConversationRead(:final conversationId, :final readerId):
        if (readerId != me) return items;
        return [for (final s in items) s.id == conversationId ? s.copyWith(unreadCount: 0) : s];
      case TypingStarted():
        return items;
      case RealtimeReconnected():
        return null;
    }
  }
}
