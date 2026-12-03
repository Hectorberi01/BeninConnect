import 'package:beninconnect/features/users/domain/entities/user.dart';

abstract interface class UsersRepository {
  /// Membres demandés, en un seul appel (ids dédoublonnés).
  Future<List<User>> getUsersByIds(Iterable<String> ids);
}
