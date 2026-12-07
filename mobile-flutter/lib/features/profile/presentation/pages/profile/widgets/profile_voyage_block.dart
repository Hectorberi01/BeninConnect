import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_enabled_provider.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:beninconnect/shared/widgets/trip_tile.dart';
import 'package:beninconnect/shared/widgets/trusted_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Bloc « Voyages » : livraisons, note, badge, trajets à venir. Masqué si rien à montrer ou module fermé.
class ProfileVoyageBlock extends ConsumerWidget {
  const ProfileVoyageBlock({super.key, required this.userId, required this.isMe});

  final String userId;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(voyagesEnabledProvider).value ?? false)) return const SizedBox.shrink();
    final stats = ref.watch(voyageStatsProvider(userId)).value;
    if (stats == null || stats.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          title: 'Voyages',
          actionLabel: isMe ? 'Gérer' : null,
          onAction: isMe ? () => context.push(AppRoutes.voyagesMine()) : null,
        ),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                VoyageTexts.plural(stats.deliveriesAsTraveler, 'livraison réussie', 'livraisons réussies'),
                style: AppTextStyles.label.copyWith(color: context.colors.text),
              ),
              if (stats.ratingCount > 0)
                Row(
                  children: [
                    StarRating(value: stats.ratingAverage, size: 13),
                    const SizedBox(width: 6),
                    MutedText(
                      '${stats.ratingAverage.toStringAsFixed(1)} · ${VoyageTexts.plural(stats.ratingCount, 'avis', 'avis')}',
                    ),
                  ],
                )
              else
                const MutedText('Pas encore d’avis comme voyageur'),
              if (stats.shipmentsDelivered > 0)
                MutedText(VoyageTexts.plural(stats.shipmentsDelivered, 'envoi reçu', 'envois reçus')),
              if (stats.trustedTraveler) ...[const SizedBox(height: 8), const TrustedTag()],
            ],
          ),
        ),
        if (stats.upcomingTrips.isNotEmpty)
          SizedBox(
            height: 150,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              children: [for (final t in stats.upcomingTrips) TripTile(key: ValueKey(t.id), trip: t)],
            ),
          ),
      ],
    );
  }
}
