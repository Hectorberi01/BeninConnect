import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class DeleteMessage {
  const DeleteMessage(this._r);

  final MessagingRepository _r;

  Future<Message> call(String conversationId, String messageId) => _r.deleteMessage(conversationId, messageId);
}
