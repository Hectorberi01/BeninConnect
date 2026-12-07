import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class DeleteConversation {
  const DeleteConversation(this._r);

  final MessagingRepository _r;

  Future<void> call(String conversationId) => _r.deleteConversation(conversationId);
}
