import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Discussion vue par le membre : l'autre participant, le dernier message, les non lus.
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.createdAt,
    required this.other,
    required this.lastMessage,
    required this.unreadCount,
    this.isBlocked = false,
    this.otherOnline = false,
    this.otherLastSeenAt,
  });

  final String id;
  final DateTime createdAt;
  final User other;
  final Message? lastMessage;
  final int unreadCount;

  /// L'un des deux a bloqué l'autre : plus aucun message possible.
  final bool isBlocked;
  final bool otherOnline;
  final DateTime? otherLastSeenAt;

  /// Date de tri et d'affichage dans la liste.
  DateTime get lastActivity => lastMessage?.sentAt ?? createdAt;

  ConversationSummary copyWith({Message? lastMessage, int? unreadCount}) => ConversationSummary(
        id: id,
        createdAt: createdAt,
        other: other,
        lastMessage: lastMessage ?? this.lastMessage,
        unreadCount: unreadCount ?? this.unreadCount,
        isBlocked: isBlocked,
        otherOnline: otherOnline,
        otherLastSeenAt: otherLastSeenAt,
      );
}
