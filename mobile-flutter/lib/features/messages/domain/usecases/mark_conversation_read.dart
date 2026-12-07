import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class MarkConversationRead {
  const MarkConversationRead(this._r);

  final MessagingRepository _r;

  Future<void> call(String conversationId) => _r.markRead(conversationId);
}
