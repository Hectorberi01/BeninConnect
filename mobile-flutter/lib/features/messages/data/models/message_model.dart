import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/messages/domain/entities/message_reply.dart';
import 'package:beninconnect/shared/models/reaction_model.dart';

/// Conversion JSON ⇄ Message (même DTO pour l'API et le temps réel).
abstract final class MessageModel {
  static Message fromJson(Map<String, Object?> json) => Message(
        id: json['id'] as String,
        conversationId: json['conversationId'] as String,
        senderId: json['senderId'] as String,
        content: json['content'] as String? ?? '',
        sentAt: _date(json['sentAt']) ?? DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
        isSimulated: json['isSimulated'] as bool? ?? false,
        reactions: ReactionModel.listFromJson(json['reactions']),
        editedAt: _date(json['editedAt']),
        isDeleted: json['isDeleted'] as bool? ?? false,
        attachment: switch (json['attachment']) {
          final Map<String, Object?> a => MessageAttachment(
              kind: kindFromJson(a['kind']) ?? AttachmentKind.file,
              fileName: a['fileName'] as String? ?? '',
              contentType: a['contentType'] as String? ?? '',
              size: (a['size'] as num?)?.toInt() ?? 0,
              durationMs: (a['durationMs'] as num?)?.toInt(),
            ),
          _ => null,
        },
        sharedPostId: json['sharedPostId'] as String?,
        replyTo: switch (json['replyTo']) {
          final Map<String, Object?> r => MessageReply(
              id: r['id'] as String,
              senderId: r['senderId'] as String,
              excerpt: r['excerpt'] as String? ?? '',
              isDeleted: r['isDeleted'] as bool? ?? false,
              kind: kindFromJson(r['kind']),
            ),
          _ => null,
        },
      );

  /// « Image », « Audio », « File ».
  static AttachmentKind? kindFromJson(Object? value) => switch (value) {
        'Image' => AttachmentKind.image,
        'Audio' => AttachmentKind.audio,
        'File' => AttachmentKind.file,
        _ => null,
      };

  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;
}
