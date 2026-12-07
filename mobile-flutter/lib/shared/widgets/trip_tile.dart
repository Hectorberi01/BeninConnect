import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/trip_route.dart';
import 'package:beninconnect/shared/widgets/voyage_person_avatar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Vignette compacte d'un trajet (profil, accueil).
class TripTile extends StatelessWidget {
  const TripTile({super.key, required this.trip});

  final TripCard trip;

  @override
  Widget build(BuildContext context) {
    final t = trip;
    return SizedBox(
      width: 180,
      child: AppCard(
        onTap: () => context.push(AppRoutes.trip(t.id)),
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VoyagePersonAvatar(person: t.traveler, size: 28),
                const SizedBox(width: 8),
                Expanded(child: MutedText(t.traveler.name, maxLines: 1)),
              ],
            ),
            const SizedBox(height: 8),
            TripRoute(fromCity: t.fromCity, toCity: t.toCity),
            const SizedBox(height: 2),
            MutedText(TripDay.format(t.departureDate)),
            const SizedBox(height: 6),
            Text(
              '${VoyageTexts.kg(t.remainingKg)} dispo.',
              style: AppTextStyles.label.copyWith(color: context.colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
