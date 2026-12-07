import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class SendPostToMember {
  const SendPostToMember(this._r);

  final MessagingRepository _r;

  /// Ouvre (ou crée) la discussion puis y envoie la publication.
  Future<Message> call(String userId, String postId, {String? note}) async {
    final conversationId = await _r.startConversation(userId);
    final text = note?.trim();
    return _r.sendPost(conversationId, postId, content: text == null || text.isEmpty ? null : text);
  }
}
