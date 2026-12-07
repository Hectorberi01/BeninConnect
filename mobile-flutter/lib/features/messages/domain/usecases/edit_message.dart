import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class EditMessage {
  const EditMessage(this._r);

  final MessagingRepository _r;

  Future<Message> call(String conversationId, String messageId, String content) =>
      _r.editMessage(conversationId, messageId, content.trim());
}
