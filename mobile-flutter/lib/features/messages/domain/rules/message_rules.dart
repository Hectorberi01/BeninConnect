import 'package:beninconnect/features/messages/domain/entities/message.dart';

/// Règles de la messagerie (mêmes que le serveur).
abstract final class MessageRules {
  static const maxLength = 2000;

  /// Délai pour modifier un message envoyé.
  static const editWindow = Duration(minutes: 15);
  static const maxAttachmentBytes = 20 * 1024 * 1024;
  static const maxVoice = Duration(minutes: 5);
  static const minVoice = Duration(milliseconds: 800);

  /// Mon message texte, envoyé il y a moins de 15 minutes.
  static bool canEdit(Message message, String me, {DateTime? now}) =>
      message.senderId == me &&
      !message.isDeleted &&
      message.attachment == null &&
      (now ?? DateTime.now()).difference(message.sentAt) < editWindow;
}
