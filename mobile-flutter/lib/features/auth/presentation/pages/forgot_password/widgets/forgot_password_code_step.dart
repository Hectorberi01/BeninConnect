import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_state.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_password_field.dart';
import 'package:beninconnect/shared/widgets/verification_code_field.dart';
import 'package:beninconnect/shared/widgets/verification_code_help.dart';
import 'package:flutter/material.dart';

/// Étape 2 : code reçu et nouveau mot de passe.
class ForgotPasswordCodeStep extends StatelessWidget {
  const ForgotPasswordCodeStep({
    super.key,
    required this.state,
    required this.codeController,
    required this.passwordController,
    required this.confirmationController,
    required this.onReset,
    required this.onResend,
  });

  final ForgotPasswordState state;
  final TextEditingController codeController;
  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final VoidCallback onReset;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VerificationCodeField(
          controller: codeController,
          label: 'Code reçu par email',
          error: state.errorOf(ForgotPasswordField.code),
        ),
        AppPasswordField(
          controller: passwordController,
          label: 'Nouveau mot de passe',
          hint: '8 caractères au moins, avec des lettres et un chiffre.',
          error: state.errorOf(ForgotPasswordField.password),
          isNewPassword: true,
          textInputAction: TextInputAction.next,
        ),
        AppPasswordField(
          controller: confirmationController,
          label: 'Confirmer le mot de passe',
          error: state.errorOf(ForgotPasswordField.confirmation),
          isNewPassword: true,
          onSubmitted: (_) => onReset(),
        ),
        VerificationCodeHelp(
          demoCode: AppConfig.demoVerificationCode,
          onUseDemoCode: () => codeController.text = AppConfig.demoVerificationCode ?? '',
          productionHint:
              'Pensez à vérifier vos courriers indésirables. Le code est valable peu de temps.',
        ),
        AppButton(label: 'Changer le mot de passe', loading: state.isSubmitting, onPressed: onReset),
        const SizedBox(height: 8),
        AppButton(label: 'Renvoyer le code', kind: AppButtonKind.ghost, onPressed: onResend),
      ],
    );
  }
}
