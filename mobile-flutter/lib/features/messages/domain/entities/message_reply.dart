import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';

/// Message cité par une réponse : extrait, vide s'il a été supprimé.
class MessageReply {
  const MessageReply({
    required this.id,
    required this.senderId,
    required this.excerpt,
    required this.isDeleted,
    this.kind,
  });

  final String id;
  final String senderId;
  final String excerpt;
  final bool isDeleted;
  final AttachmentKind? kind;
}
