import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/rating_summary.dart';
import 'package:beninconnect/shared/widgets/verification_tag.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Photo, nom, note, badges et statut juridique.
class ProviderHero extends StatelessWidget {
  const ProviderHero({super.key, required this.provider});

  final ProviderDetail provider;

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final photo = p.photoPath;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppAvatar(
            initials: ServiceTexts.initials(p.displayName),
            color: context.colors.primary,
            imagePath: photo,
            size: 88,
            onTap: photo == null ? null : () => context.push(AppRoutes.photos, extra: PhotoViewerArgs(paths: [photo])),
          ),
          const SizedBox(height: 8),
          Text(p.displayName, textAlign: TextAlign.center, style: AppTextStyles.h2.copyWith(color: context.colors.text)),
          const SizedBox(height: 6),
          RatingSummary(average: p.ratingAverage, count: p.ratingCount),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              VerificationTag(level: p.verificationLevel),
              AppTag(label: p.legalStatus.label, tone: AppTagTone.neutral),
            ],
          ),
        ],
      ),
    );
  }
}
