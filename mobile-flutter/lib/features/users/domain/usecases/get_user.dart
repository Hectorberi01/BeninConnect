import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';

class GetUser {
  const GetUser(this._repository);

  final UsersRepository _repository;

  Future<User> call(String id) => _repository.getUser(id);
}
