import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class SaveSession {
  const SaveSession(this._repository);

  final AuthRepository _repository;

  Future<void> call(AuthSession session, {required bool remember}) =>
      _repository.saveSession(session, remember: remember);
}
