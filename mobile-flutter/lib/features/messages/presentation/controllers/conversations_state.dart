import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Mes discussions, de la plus récente à la plus ancienne.
class ConversationsState {
  const ConversationsState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.openConversationId,
    this.errorMessage,
  });

  final LoadStatus status;
  final List<ConversationSummary> items;

  /// Discussion affichée : ses nouveaux messages ne comptent pas comme non lus.
  final String? openConversationId;
  final String? errorMessage;

  int get unreadTotal => items.fold(0, (sum, s) => sum + s.unreadCount);

  ConversationsState copyWith({
    LoadStatus? status,
    List<ConversationSummary>? items,
    String? Function()? openConversationId,
    String? errorMessage,
  }) {
    return ConversationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      openConversationId: openConversationId == null ? this.openConversationId : openConversationId(),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
