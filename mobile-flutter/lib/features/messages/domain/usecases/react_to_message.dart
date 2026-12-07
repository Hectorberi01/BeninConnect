import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class ReactToMessage {
  const ReactToMessage(this._r);

  final MessagingRepository _r;

  Future<Message> call(String conversationId, String messageId, String emoji) =>
      _r.react(conversationId, messageId, emoji);
}
