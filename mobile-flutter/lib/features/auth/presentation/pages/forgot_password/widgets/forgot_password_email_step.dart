import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Étape 1 : adresse email.
class ForgotPasswordEmailStep extends StatelessWidget {
  const ForgotPasswordEmailStep({
    super.key,
    required this.emailController,
    required this.isSubmitting,
    required this.onSend,
    required this.onBackToLogin,
    this.emailError,
  });

  final TextEditingController emailController;
  final bool isSubmitting;
  final VoidCallback onSend;
  final VoidCallback onBackToLogin;
  final String? emailError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: emailController,
          label: 'Adresse email',
          error: emailError,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => onSend(),
        ),
        AppButton(label: 'Recevoir le code', loading: isSubmitting, onPressed: onSend),
        const SizedBox(height: 8),
        AppButton(label: 'Retour à la connexion', kind: AppButtonKind.ghost, onPressed: onBackToLogin),
      ],
    );
  }
}
