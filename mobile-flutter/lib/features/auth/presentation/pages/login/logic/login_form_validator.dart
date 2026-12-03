import 'package:beninconnect/core/utils/form_validators.dart';

/// Erreurs des champs de connexion.
class LoginFieldErrors {
  const LoginFieldErrors({this.email, this.password});

  final String? email;
  final String? password;

  bool get hasErrors => email != null || password != null;
}

abstract final class LoginFormValidator {
  static LoginFieldErrors validate({required String email, required String password}) =>
      LoginFieldErrors(
        email: FormValidators.email(email),
        password: password.isEmpty ? 'Le mot de passe est obligatoire.' : null,
      );
}
