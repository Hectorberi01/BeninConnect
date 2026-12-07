import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class GetConversation {
  const GetConversation(this._r);

  final MessagingRepository _r;

  Future<ConversationSummary> call(String id) => _r.getConversation(id);
}
