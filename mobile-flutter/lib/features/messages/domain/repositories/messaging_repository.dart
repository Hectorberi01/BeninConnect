import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';

abstract interface class MessagingRepository {
  Future<List<ConversationSummary>> getConversations();

  Future<ConversationSummary> getConversation(String id);

  Future<List<Message>> getMessages(String conversationId);

  Future<Message> sendMessage(String conversationId, String content, {String? replyToId});

  /// Publication envoyée en message privé, avec un mot facultatif.
  Future<Message> sendPost(String conversationId, String postId, {String? content});

  Future<Message> sendAttachment(
    String conversationId,
    OutgoingFile file, {
    String? replyToId,
    void Function(double ratio)? onProgress,
  });

  /// Lien signé (10 min) vers la pièce jointe.
  Future<String> attachmentUrl(String messageId);

  Future<Message> editMessage(String conversationId, String messageId, String content);

  Future<Message> deleteMessage(String conversationId, String messageId);

  /// Même emoji : retire ; autre : remplace.
  Future<Message> react(String conversationId, String messageId, String emoji);

  Future<void> markRead(String conversationId);

  /// Retirée de ma liste ; l'autre garde son historique.
  Future<void> deleteConversation(String conversationId);

  /// Identifiant de la discussion (créée si besoin).
  Future<String> startConversation(String otherUserId);

  /// Discussion avec l'équipe BéninConnect.
  Future<String> openSupport();
}
