import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/tax_notice.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:flutter/material.dart';

/// Présentation avant la création du profil : étapes, rappels, « Commencer ».
class ProviderIntro extends StatelessWidget {
  const ProviderIntro({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        Text('Proposez vos services', style: AppTextStyles.h2.copyWith(color: colors.text)),
        const SizedBox(height: 4),
        const MutedText(
          'Coiffure, ménage, cours, traiteur, déménagement… Les membres vous trouvent et vous contactent. '
          'Pas besoin d’entreprise pour commencer.',
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              for (final (i, step) in ServiceTexts.introSteps.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: colors.primaryLight, shape: BoxShape.circle),
                        child: Text('${i + 1}', style: AppTextStyles.label.copyWith(color: colors.primary)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(step, style: AppTextStyles.body.copyWith(color: colors.text))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const TaxNotice(),
        const NoticeBox(
          icon: Icons.handshake_outlined,
          text: 'BéninConnect met en relation : vous fixez vos prix et êtes payé directement par vos clients.',
        ),
        const SizedBox(height: 16),
        AppButton(label: 'Commencer', icon: Icons.arrow_forward, onPressed: onStart),
      ],
    );
  }
}
