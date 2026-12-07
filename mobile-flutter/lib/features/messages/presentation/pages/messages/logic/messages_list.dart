import 'package:beninconnect/core/utils/text_search.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/rules/message_preview.dart';

/// Liste affichée : la discussion avec l'équipe (épinglée) et les autres, filtrées.
class MessagesList {
  const MessagesList._({required this.support, required this.showSupport, required this.others});

  factory MessagesList.of(List<ConversationSummary> items, {required String query, required String me}) {
    final q = query.trim();
    final support = items.where((s) => s.other.isOfficial).firstOrNull;
    bool matches(ConversationSummary s) =>
        TextSearch.matches(s.other.displayName, q) || TextSearch.matches(MessagePreview.ofSummary(s, me), q);
    return MessagesList._(
      support: support,
      // Toujours proposée sans recherche, même avant le premier message.
      showSupport: q.isEmpty ||
          TextSearch.matches('BéninConnect support aide', q) ||
          (support != null && matches(support)),
      others: [for (final s in items) if (!s.other.isOfficial && (q.isEmpty || matches(s))) s],
    );
  }

  final ConversationSummary? support;
  final bool showSupport;
  final List<ConversationSummary> others;
}
