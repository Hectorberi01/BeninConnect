import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/file_attachment.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/photo_attachment.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/voice_attachment.dart';
import 'package:flutter/material.dart';

/// Pièce jointe d'un message : photo, message vocal ou document.
class MessageAttachmentView extends StatelessWidget {
  const MessageAttachmentView({super.key, required this.message, required this.attachment, required this.mine});

  final Message message;
  final MessageAttachment attachment;
  final bool mine;

  @override
  Widget build(BuildContext context) => switch (attachment.kind) {
        AttachmentKind.image => PhotoAttachment(messageId: message.id, mine: mine),
        AttachmentKind.audio => VoiceAttachment(
            messageId: message.id,
            durationMs: attachment.durationMs ?? 0,
            mine: mine,
          ),
        AttachmentKind.file => FileAttachment(messageId: message.id, attachment: attachment, mine: mine),
      };
}
