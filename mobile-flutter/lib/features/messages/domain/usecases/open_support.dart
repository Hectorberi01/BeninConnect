import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class OpenSupport {
  const OpenSupport(this._r);

  final MessagingRepository _r;

  Future<String> call() => _r.openSupport();
}
