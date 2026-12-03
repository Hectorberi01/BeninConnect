import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// « Vérifier » et « Renvoyer le code ».
class VerifyEmailActions extends StatelessWidget {
  const VerifyEmailActions({
    super.key,
    required this.isSubmitting,
    required this.onVerify,
    required this.onResend,
  });

  final bool isSubmitting;
  final VoidCallback onVerify;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(label: 'Vérifier', loading: isSubmitting, onPressed: onVerify),
        const SizedBox(height: 8),
        AppButton(label: 'Renvoyer le code', kind: AppButtonKind.ghost, onPressed: onResend),
      ],
    );
  }
}
