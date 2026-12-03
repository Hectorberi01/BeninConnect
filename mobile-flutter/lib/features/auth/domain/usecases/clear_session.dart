import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class ClearSession {
  const ClearSession(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.clearSession();
}
