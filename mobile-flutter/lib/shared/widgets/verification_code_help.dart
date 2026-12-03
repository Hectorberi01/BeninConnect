import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/info_box.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// Aide sous un champ de code : code de démonstration (API de dev) ou rappel des spams.
class VerificationCodeHelp extends StatelessWidget {
  const VerificationCodeHelp({
    super.key,
    required this.demoCode,
    required this.onUseDemoCode,
    this.productionHint = 'Pensez à vérifier vos courriers indésirables.',
  });

  final String? demoCode;
  final VoidCallback onUseDemoCode;
  final String productionHint;

  @override
  Widget build(BuildContext context) {
    final code = demoCode;
    if (code == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: MutedText(productionHint, textAlign: TextAlign.center),
      );
    }
    final colors = context.colors;
    return InfoBox(
      icon: Icons.science_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Démonstration : aucun email n'est envoyé. Le code est $code.",
            style: AppTextStyles.caption.copyWith(color: colors.primaryDark),
          ),
          const SizedBox(height: 4),
          TextLink(label: 'Utiliser le code', onTap: onUseDemoCode),
        ],
      ),
    );
  }
}
