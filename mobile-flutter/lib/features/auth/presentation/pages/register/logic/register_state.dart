import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_field.dart';

/// État de l'écran d'inscription.
class RegisterState {
  const RegisterState({
    this.termsAccepted = false,
    this.isSubmitting = false,
    this.errors = const {},
    this.formError,
  });

  final bool termsAccepted;
  final bool isSubmitting;
  final Map<RegisterField, String> errors;
  final String? formError;

  String? errorOf(RegisterField field) => errors[field];

  RegisterState copyWith({
    bool? termsAccepted,
    bool? isSubmitting,
    Map<RegisterField, String>? errors,
    String? formError,
  }) {
    return RegisterState(
      termsAccepted: termsAccepted ?? this.termsAccepted,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errors: errors ?? this.errors,
      formError: formError,
    );
  }
}
