import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

import '../users/user_fixture.dart';

Message messageFixture({
  String id = 'm1',
  String conversationId = 'c1',
  String senderId = 'me',
  String content = 'Bonjour',
  DateTime? sentAt,
  bool isRead = false,
  bool isDeleted = false,
  MessageAttachment? attachment,
  String? sharedPostId,
}) =>
    Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      content: content,
      sentAt: sentAt ?? DateTime(2026, 12, 3, 10),
      isRead: isRead,
      reactions: const [],
      isDeleted: isDeleted,
      attachment: attachment,
      sharedPostId: sharedPostId,
    );

ConversationSummary summaryFixture({
  String id = 'c1',
  User? other,
  Message? lastMessage,
  int unread = 0,
  bool isBlocked = false,
}) =>
    ConversationSummary(
      id: id,
      createdAt: DateTime(2026, 12),
      other: other ?? userFixture(id: 'other'),
      lastMessage: lastMessage,
      unreadCount: unread,
      isBlocked: isBlocked,
    );
