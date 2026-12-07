import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class UpdateCachedUser {
  const UpdateCachedUser(this._repository);

  final AuthRepository _repository;

  Future<void> call(User user) => _repository.updateCachedUser(user);
}
