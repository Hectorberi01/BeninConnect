import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';

class SearchUsers {
  const SearchUsers(this._repository);

  final UsersRepository _repository;

  Future<List<User>> call(String query) =>
      query.trim().isEmpty ? Future.value(const []) : _repository.searchUsers(query.trim());
}
