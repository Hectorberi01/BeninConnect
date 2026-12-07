import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call(
      {required String email, 
        required String password
      }) =>
      _repository.login(email: email.trim(), password: password);
}
