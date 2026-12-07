import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:beninconnect/shared/widgets/trusted_tag.dart';
import 'package:beninconnect/shared/widgets/voyage_person_avatar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Voyageur : note, livraisons réussies, badge ; appui vers son profil.
class TravelerCard extends StatelessWidget {
  const TravelerCard({super.key, required this.detail});

  final TripDetail detail;

  @override
  Widget build(BuildContext context) {
    final t = detail.trip;
    return AppCard(
      onTap: () => context.push(AppRoutes.user(t.traveler.id)),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VoyagePersonAvatar(person: t.traveler, size: 48),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.traveler.name, style: AppTextStyles.label.copyWith(fontSize: 16, color: context.colors.text)),
                    if (t.travelerReviewCount > 0)
                      Row(
                        children: [
                          StarRating(value: t.travelerRating),
                          const SizedBox(width: 4),
                          MutedText(
                            '${t.travelerRating.toStringAsFixed(1)} · ${VoyageTexts.plural(t.travelerReviewCount, 'avis', 'avis')}',
                          ),
                        ],
                      )
                    else
                      const MutedText('Pas encore d’avis'),
                    MutedText(VoyageTexts.plural(detail.travelerDeliveries, 'livraison réussie', 'livraisons réussies')),
                  ],
                ),
              ),
            ],
          ),
          if (t.trustedTraveler) ...[const SizedBox(height: 8), const TrustedTag()],
        ],
      ),
    );
  }
}
