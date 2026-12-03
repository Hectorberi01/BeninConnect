import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// « Pas encore de compte ? Créer un compte ».
class RegisterPrompt extends StatelessWidget {
  const RegisterPrompt({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const MutedText('Pas encore de compte ? ', style: AppTextStyles.body),
          TextLink(
            label: 'Créer un compte',
            onTap: onTap,
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
