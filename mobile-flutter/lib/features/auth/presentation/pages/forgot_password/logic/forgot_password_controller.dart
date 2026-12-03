import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/di/auth_providers.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_state.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_validator.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final forgotPasswordControllerProvider =
    NotifierProvider.autoDispose<ForgotPasswordController, ForgotPasswordState>(
  ForgotPasswordController.new,
);

/// Mot de passe oublié : envoi du code, nouveau mot de passe, connexion directe.
class ForgotPasswordController extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  void backToEmailStep() =>
      state = state.copyWith(step: ForgotPasswordStep.email, errors: const {});

  Future<void> sendCode(String email) async {
    if (state.isSubmitting) return;
    final errors = ForgotPasswordValidator.validateEmail(email);
    state = state.copyWith(errors: errors);
    if (errors.isNotEmpty) return;

    state = state.copyWith(isSubmitting: true);
    try {
      await ref.read(requestPasswordResetProvider)(email);
      if (ref.mounted) {
        state = state.copyWith(step: ForgotPasswordStep.code, isSubmitting: false);
      }
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isSubmitting: false,
          errors: {ForgotPasswordField.email: AppException.messageOf(e)},
        );
      }
    }
  }

  Future<ActionOutcome> resendCode(String email) async {
    try {
      await ref.read(requestPasswordResetProvider)(email);
      return ActionOutcome.success('Un nouveau code a été envoyé à ${email.trim()}.');
    } catch (e) {
      return ActionOutcome.failure(AppException.messageOf(e));
    }
  }

  /// Vrai si le mot de passe est changé et la session ouverte.
  Future<bool> reset({
    required String email,
    required String code,
    required String password,
    required String confirmation,
  }) async {
    if (state.isSubmitting) return false;
    final errors = ForgotPasswordValidator.validateReset(
      code: code,
      password: password,
      confirmation: confirmation,
    );
    state = state.copyWith(errors: errors);
    if (errors.isNotEmpty) return false;

    state = state.copyWith(isSubmitting: true);
    final resetPassword = ref.read(resetPasswordProvider);
    final login = ref.read(loginProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    final remember = ref.read(preferencesControllerProvider).rememberMe;
    try {
      await resetPassword(email: email, code: code, newPassword: password);
      final result = await login(email: email, password: password);
      await session.start(result, remember: remember);
      return true;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isSubmitting: false,
          errors: {ForgotPasswordField.code: AppException.messageOf(e)},
        );
      }
      return false;
    }
  }
}
