import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/messages/domain/entities/message_reply.dart';
import 'package:beninconnect/shared/models/reaction.dart';

/// Message d'une discussion.
class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.sentAt,
    required this.isRead,
    required this.reactions,
    this.isSimulated = false,
    this.editedAt,
    this.isDeleted = false,
    this.attachment,
    this.sharedPostId,
    this.replyTo,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime sentAt;
  final bool isRead;
  final List<Reaction> reactions;
  final bool isSimulated;
  final DateTime? editedAt;

  /// Supprimé par l'expéditeur : affiché « Message supprimé ».
  final bool isDeleted;
  final MessageAttachment? attachment;

  /// Publication envoyée dans la discussion.
  final String? sharedPostId;
  final MessageReply? replyTo;

  Message copyWith({bool? isRead, List<Reaction>? reactions}) => Message(
        id: id,
        conversationId: conversationId,
        senderId: senderId,
        content: content,
        sentAt: sentAt,
        isRead: isRead ?? this.isRead,
        reactions: reactions ?? this.reactions,
        isSimulated: isSimulated,
        editedAt: editedAt,
        isDeleted: isDeleted,
        attachment: attachment,
        sharedPostId: sharedPostId,
        replyTo: replyTo,
      );
}
