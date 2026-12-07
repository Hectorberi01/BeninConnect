import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class StartConversation {
  const StartConversation(this._r);

  final MessagingRepository _r;

  Future<String> call(String otherUserId) => _r.startConversation(otherUserId);
}
