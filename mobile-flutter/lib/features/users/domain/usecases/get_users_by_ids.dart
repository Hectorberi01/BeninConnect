import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';

/// Résout des membres par identifiant, indexés par id.
class GetUsersByIds {
  const GetUsersByIds(this._repository);

  final UsersRepository _repository;

  Future<Map<String, User>> call(Iterable<String> ids) async {
    final users = await _repository.getUsersByIds(ids);
    return {for (final user in users) user.id: user};
  }
}
