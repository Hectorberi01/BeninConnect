import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';

/// Canal temps réel de la messagerie.
abstract interface class ChatRealtimeRepository {
  Stream<ChatEvent> get events;

  /// Connexion tant que la session est ouverte (reconnexion automatique).
  void start();

  void stop();

  /// Retour au premier plan : reconnecte si le système a coupé la connexion.
  void resume();

  /// « En train d'écrire » envoyé à l'autre participant.
  void sendTyping(String conversationId);
}
