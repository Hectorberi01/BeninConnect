import 'package:beninconnect/features/messages/data/models/message_model.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';

abstract final class ConversationSummaryModel {
  static ConversationSummary fromJson(Map<String, Object?> json) {
    final conversation = json['conversation']! as Map<String, Object?>;
    return ConversationSummary(
      id: conversation['id'] as String,
      createdAt: DateTime.tryParse(conversation['createdAt'] as String? ?? '') ?? DateTime.now(),
      other: UserModel.fromJson(json['otherParticipant']! as Map<String, Object?>),
      lastMessage: switch (json['lastMessage']) {
        final Map<String, Object?> m => MessageModel.fromJson(m),
        _ => null,
      },
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      isBlocked: json['isBlocked'] as bool? ?? false,
      otherOnline: json['otherOnline'] as bool? ?? false,
      otherLastSeenAt: DateTime.tryParse(json['otherLastSeenAt'] as String? ?? ''),
    );
  }
}
