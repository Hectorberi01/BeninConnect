import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class SendAttachment {
  const SendAttachment(this._r);

  final MessagingRepository _r;

  Future<Message> call(
    String conversationId,
    OutgoingFile file, {
    String? replyToId,
    void Function(double ratio)? onProgress,
  }) =>
      _r.sendAttachment(conversationId, file, replyToId: replyToId, onProgress: onProgress);
}
