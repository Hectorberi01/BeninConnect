import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<void> call(Registration registration) => _repository.register(registration);
}
