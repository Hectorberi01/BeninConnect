import 'package:beninconnect/features/auth/presentation/pages/login/logic/login_form_validator.dart';

/// État de l'écran de connexion.
class LoginState {
  const LoginState({
    required this.rememberMe,
    this.isSubmitting = false,
    this.fieldErrors = const LoginFieldErrors(),
    this.formError,
  });

  final bool rememberMe;
  final bool isSubmitting;
  final LoginFieldErrors fieldErrors;

  /// Erreur renvoyée par l'API (identifiants refusés, réseau…).
  final String? formError;

  LoginState copyWith({
    bool? rememberMe,
    bool? isSubmitting,
    LoginFieldErrors? fieldErrors,
    String? formError,
  }) {
    return LoginState(
      rememberMe: rememberMe ?? this.rememberMe,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      formError: formError,
    );
  }
}
