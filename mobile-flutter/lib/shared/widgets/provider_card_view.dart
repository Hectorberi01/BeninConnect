import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/verification_level.dart';
import 'package:beninconnect/features/services/domain/rules/service_price.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/mappers/category_icons.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/provider_favorite_button.dart';
import 'package:beninconnect/shared/widgets/rating_summary.dart';
import 'package:beninconnect/shared/widgets/verification_tag.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Carte d'un prestataire : photo, catégorie, note, badges, ville, prix.
class ProviderCardView extends StatelessWidget {
  const ProviderCardView({super.key, required this.provider});

  final ProviderCard provider;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final p = provider;
    final distance = p.distanceKm == null ? '' : ' · à ${p.distanceKm!.round()} km';
    return AppCard(
      onTap: () => context.push(AppRoutes.serviceProvider(p.id)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(initials: ServiceTexts.initials(p.displayName), color: colors.primary, imagePath: p.photoPath, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 16, color: colors.text),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(CategoryIcons.of(p.categoryIcon), size: 14, color: colors.primary),
                        const SizedBox(width: 4),
                        Expanded(child: MutedText(p.categoryName, maxLines: 1)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RatingSummary(average: p.ratingAverage, count: p.ratingCount),
                  ],
                ),
              ),
              ProviderFavoriteButton(providerId: p.id, initial: p.isFavorite),
            ],
          ),
          if (p.verificationLevel != VerificationLevel.none || p.servesAtHome || p.hasPremises) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                VerificationTag(level: p.verificationLevel),
                if (p.servesAtHome) const AppTag(label: 'À domicile', tone: AppTagTone.neutral),
                if (p.hasPremises) const AppTag(label: 'Sur place', tone: AppTagTone.neutral),
              ],
            ),
          ],
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border, width: 0.5))),
            child: Row(
              children: [
                Icon(Icons.place_outlined, size: 16, color: colors.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: MutedText('${p.city}$distance', maxLines: 1)),
                Text(
                  ServicePrice.of(PriceType.from, p.priceFrom, p.currency),
                  style: AppTextStyles.label.copyWith(color: colors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
