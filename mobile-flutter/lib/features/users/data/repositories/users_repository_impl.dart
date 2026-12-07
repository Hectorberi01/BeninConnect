import 'package:beninconnect/features/users/data/datasources/users_remote_data_source.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  UsersRepositoryImpl(this._remote);

  final UsersRemoteDataSource _remote;

  @override
  Future<User> getUser(String id) => _remote.getUser(id);

  @override
  Future<List<User>> searchUsers(String query) => _remote.search(query);

  @override
  Future<List<User>> getUsersByIds(Iterable<String> ids) async {
    final unique = ids.toSet().toList();
    if (unique.isEmpty) return const [];
    return _remote.getBatch(unique);
  }
}
