import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class GetMessages {
  const GetMessages(this._r);

  final MessagingRepository _r;

  Future<List<Message>> call(String conversationId) => _r.getMessages(conversationId);
}
