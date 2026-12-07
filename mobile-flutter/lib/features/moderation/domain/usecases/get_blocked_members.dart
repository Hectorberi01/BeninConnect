import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class GetBlockedMembers {
  const GetBlockedMembers(this._repository);

  final ModerationRepository _repository;

  Future<List<User>> call() => _repository.getBlockedMembers();
}
