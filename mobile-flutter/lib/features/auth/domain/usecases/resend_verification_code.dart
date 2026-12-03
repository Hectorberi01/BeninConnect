import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class ResendVerificationCode {
  const ResendVerificationCode(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) => _repository.resendVerificationCode(email);
}
