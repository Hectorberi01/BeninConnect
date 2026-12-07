import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class SendMessage {
  const SendMessage(this._r);

  final MessagingRepository _r;

  Future<Message> call(String conversationId, String content, {String? replyToId}) =>
      _r.sendMessage(conversationId, content.trim(), replyToId: replyToId);
}
