import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _repository.resetPassword(email: email.trim(), code: code.trim(), newPassword: newPassword);
}
