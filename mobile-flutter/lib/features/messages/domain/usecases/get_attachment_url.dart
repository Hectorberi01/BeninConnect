import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class GetAttachmentUrl {
  const GetAttachmentUrl(this._r);

  final MessagingRepository _r;

  Future<String> call(String messageId) => _r.attachmentUrl(messageId);
}
