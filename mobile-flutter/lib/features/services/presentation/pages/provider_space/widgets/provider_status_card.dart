import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/rating_summary.dart';
import 'package:beninconnect/shared/widgets/verification_tag.dart';
import 'package:flutter/material.dart';

/// Statut du profil, message de l'équipe et envoi en vérification.
class ProviderStatusCard extends StatelessWidget {
  const ProviderStatusCard({
    super.key,
    required this.provider,
    required this.onEdit,
    required this.onSubmit,
    required this.submitting,
  });

  final MyProvider provider;
  final VoidCallback onEdit;
  final VoidCallback onSubmit;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final p = provider;
    final status = p.status;
    return AppCard(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(
                initials: ServiceTexts.initials(p.profile.displayName),
                color: colors.primary,
                imagePath: p.profile.photoPath,
                size: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.profile.displayName, style: AppTextStyles.label.copyWith(fontSize: 17, color: colors.text)),
                    MutedText('${p.profile.city} · rayon ${p.profile.serviceRadiusKm} km'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        AppTag(
                          label: ServiceTexts.statusLabel(status),
                          tone: switch (status) {
                            ProviderStatus.active => AppTagTone.primary,
                            ProviderStatus.draft => AppTagTone.neutral,
                            _ => AppTagTone.warning,
                          },
                        ),
                        VerificationTag(level: p.verificationLevel),
                        if (p.hiddenReason != ServiceHiddenReason.none)
                          const AppTag(label: 'Masqué, en revue', tone: AppTagTone.warning),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Modifier mon profil',
                icon: Icon(Icons.edit_outlined, color: colors.primary),
                onPressed: onEdit,
              ),
            ],
          ),
          const SizedBox(height: 10),
          MutedText(ServiceTexts.statusText(status)),
          if (p.reviewNote case final note?)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: colors.warningLight, borderRadius: BorderRadius.circular(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.feedback_outlined, size: 18, color: colors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Message de l’équipe : $note',
                      style: AppTextStyles.body.copyWith(color: colors.text),
                    ),
                  ),
                ],
              ),
            ),
          if (status == ProviderStatus.active) ...[
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: RatingSummary(average: p.ratingAverage, count: p.ratingCount)),
          ],
          if (status == ProviderStatus.draft) ...[
            const SizedBox(height: 12),
            AppButton(
              label: 'Envoyer en vérification',
              icon: Icons.send_outlined,
              loading: submitting,
              onPressed: p.offerings.isEmpty ? null : onSubmit,
            ),
          ],
        ],
      ),
    );
  }
}
