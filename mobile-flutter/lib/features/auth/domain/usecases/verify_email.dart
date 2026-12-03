import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class VerifyEmail {
  const VerifyEmail(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({required String email, required String code}) =>
      _repository.verifyEmail(email: email, code: code.trim());
}
