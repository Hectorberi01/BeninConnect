import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:beninconnect/shared/widgets/trip_route.dart';
import 'package:beninconnect/shared/widgets/voyage_person_avatar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Carte d'un trajet : voyageur, itinéraire, date, kilos disponibles, prix, colis acceptés.
class TripCardView extends StatelessWidget {
  const TripCardView({super.key, required this.trip});

  final TripCard trip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = trip;
    return AppCard(
      onTap: () => context.push(AppRoutes.trip(t.id)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VoyagePersonAvatar(person: t.traveler),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.traveler.name, maxLines: 1, style: AppTextStyles.label.copyWith(color: colors.text)),
                    if (t.travelerReviewCount > 0)
                      Row(
                        children: [
                          StarRating(value: t.travelerRating, size: 12),
                          const SizedBox(width: 4),
                          MutedText('${t.travelerRating.toStringAsFixed(1)} (${t.travelerReviewCount})'),
                        ],
                      )
                    else
                      const MutedText('Nouveau voyageur'),
                  ],
                ),
              ),
              if (t.trustedTraveler) Icon(Icons.verified_user, size: 20, color: colors.primary),
            ],
          ),
          const SizedBox(height: 10),
          TripRoute(fromCity: t.fromCity, toCity: t.toCity),
          const SizedBox(height: 2),
          MutedText('${TripDay.format(t.departureDate)} · ${VoyageTexts.countries(t.fromCountry, t.toCountry)}'),
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border, width: 0.5))),
            child: Row(
              children: [
                Icon(Icons.luggage_outlined, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  '${VoyageTexts.kg(t.remainingKg)} disponibles',
                  style: AppTextStyles.label.copyWith(color: colors.primary),
                ),
                const Spacer(),
                MutedText(VoyageTexts.price(t.pricePerKg, t.currency)),
              ],
            ),
          ),
          if (t.acceptedCategories.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in t.acceptedCategories) AppTag(label: c.label, tone: AppTagTone.neutral),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
