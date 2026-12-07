import 'package:beninconnect/features/users/domain/entities/user.dart';

abstract interface class UsersRepository {
  Future<User> getUser(String id);

  /// Membres demandés, en un seul appel (ids dédoublonnés).
  Future<List<User>> getUsersByIds(Iterable<String> ids);

  /// Membres dont le nom commence par la recherche.
  Future<List<User>> searchUsers(String query);
}
