import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:beninconnect/features/auth/di/auth_providers.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/verify_email/logic/verify_email_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final verifyEmailControllerProvider =
    NotifierProvider.autoDispose<VerifyEmailController, VerifyEmailState>(VerifyEmailController.new);

/// Vérification du code reçu par email, puis connexion directe.
class VerifyEmailController extends Notifier<VerifyEmailState> {
  @override
  VerifyEmailState build() => const VerifyEmailState();

  /// Vrai si l'email est vérifié et la session ouverte.
  Future<bool> verify({required String email, required String code}) async {
    if (state.isSubmitting) return false;
    final error = FormValidators.verificationCode(code);
    if (error != null) {
      state = VerifyEmailState(error: error);
      return false;
    }
    state = const VerifyEmailState(isSubmitting: true);
    final verifyEmail = ref.read(verifyEmailProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      final result = await verifyEmail(email: email, code: code);
      await session.start(result, remember: true);
      return true;
    } catch (e) {
      if (ref.mounted) state = VerifyEmailState(error: AppException.messageOf(e));
      return false;
    }
  }

  Future<ActionOutcome> resendCode(String email) async {
    try {
      await ref.read(resendVerificationCodeProvider)(email);
      final demoCode = AppConfig.demoVerificationCode;
      return ActionOutcome.success(
        demoCode != null
            ? "Nouveau code simulé : $demoCode (aucun email n'est envoyé)."
            : 'Un nouveau code a été envoyé à $email.',
      );
    } catch (e) {
      return ActionOutcome.failure(AppException.messageOf(e));
    }
  }
}
