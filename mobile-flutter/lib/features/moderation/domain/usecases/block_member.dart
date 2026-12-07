import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';

class BlockMember {
  const BlockMember(this._repository);

  final ModerationRepository _repository;

  Future<void> call(String userId) => _repository.blockMember(userId);
}
