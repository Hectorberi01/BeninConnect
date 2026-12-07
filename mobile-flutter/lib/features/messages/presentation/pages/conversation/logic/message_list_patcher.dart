import 'package:beninconnect/features/messages/domain/entities/message.dart';

/// Mise à jour de la liste des messages (envoi, temps réel, accusé de lecture).
abstract final class MessageListPatcher {
  /// Remplace le message s'il existe, sinon l'ajoute ; ordre chronologique conservé.
  static List<Message> upsert(List<Message> messages, Message message) {
    final index = messages.indexWhere((m) => m.id == message.id);
    if (index >= 0) return [...messages]..[index] = message;
    return [...messages, message]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  /// L'autre a lu : mes messages passent à « lu ».
  static List<Message> markReadBy(List<Message> messages, String readerId) => [
        for (final m in messages) m.senderId != readerId && !m.isRead ? m.copyWith(isRead: true) : m,
      ];
}
