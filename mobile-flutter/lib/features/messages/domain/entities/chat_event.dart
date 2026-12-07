import 'package:beninconnect/features/messages/domain/entities/message.dart';

/// Événement temps réel de la messagerie.
sealed class ChatEvent {
  const ChatEvent();
}

class MessageCreated extends ChatEvent {
  const MessageCreated(this.message);
  final Message message;
}

/// Modification, suppression ou réaction.
class MessageUpdated extends ChatEvent {
  const MessageUpdated(this.message);
  final Message message;
}

class ConversationRead extends ChatEvent {
  const ConversationRead(this.conversationId, this.readerId);
  final String conversationId;
  final String readerId;
}

class TypingStarted extends ChatEvent {
  const TypingStarted(this.conversationId, this.userId);
  final String conversationId;
  final String userId;
}

/// Connexion rétablie : des messages ont pu être manqués.
class RealtimeReconnected extends ChatEvent {
  const RealtimeReconnected();
}
