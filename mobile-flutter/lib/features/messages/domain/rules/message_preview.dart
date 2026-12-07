import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';

/// Aperçu d'un message (liste des conversations, réponse en cours).
abstract final class MessagePreview {
  static String of(Message m) {
    if (m.isDeleted) return 'Message supprimé';
    if (m.sharedPostId != null && m.content.isEmpty) return '📰 Publication partagée';
    return switch (m.attachment?.kind) {
      AttachmentKind.image => m.content.isEmpty ? '📷 Photo' : '📷 ${m.content}',
      AttachmentKind.audio => '🎤 Message vocal',
      AttachmentKind.file => '📄 ${m.attachment!.fileName}',
      null => m.content,
    };
  }

  /// Ligne de la liste : « Vous : … » pour mes messages.
  static String ofSummary(ConversationSummary s, String me) {
    final last = s.lastMessage;
    if (last == null) return 'Nouvelle conversation';
    final text = of(last);
    return last.senderId == me && !last.isDeleted ? 'Vous : $text' : text;
  }
}
