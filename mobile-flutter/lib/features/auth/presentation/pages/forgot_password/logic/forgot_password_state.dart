import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';

/// État du mot de passe oublié.
class ForgotPasswordState {
  const ForgotPasswordState({
    this.step = ForgotPasswordStep.email,
    this.isSubmitting = false,
    this.errors = const {},
  });

  final ForgotPasswordStep step;
  final bool isSubmitting;
  final Map<ForgotPasswordField, String> errors;

  String? errorOf(ForgotPasswordField field) => errors[field];

  ForgotPasswordState copyWith({
    ForgotPasswordStep? step,
    bool? isSubmitting,
    Map<ForgotPasswordField, String>? errors,
  }) {
    return ForgotPasswordState(
      step: step ?? this.step,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errors: errors ?? this.errors,
    );
  }
}
