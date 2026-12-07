import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';

class UnblockMember {
  const UnblockMember(this._repository);

  final ModerationRepository _repository;

  Future<void> call(String userId) => _repository.unblockMember(userId);
}
