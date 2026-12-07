import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class GetConversations {
  const GetConversations(this._r);

  final MessagingRepository _r;

  Future<List<ConversationSummary>> call() => _r.getConversations();
}
