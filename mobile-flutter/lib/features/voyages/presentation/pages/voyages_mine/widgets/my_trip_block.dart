import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/my_trip.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/logic/trip_actions_flow.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/widgets/booking_card.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/trip_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Un de mes trajets : remplissage, demandes à traiter, actions, réservations reçues.
class MyTripBlock extends ConsumerWidget {
  const MyTripBlock({super.key, required this.myTrip});

  final MyTrip myTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = myTrip.detail.trip;
    final active = t.isActive;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TripRoute(fromCity: t.fromCity, toCity: t.toCity),
                    MutedText(
                      '${TripDay.format(t.departureDate, withYear: true)} · '
                      '${VoyageTexts.kg(t.capacityKg - t.remainingKg)} réservés sur ${VoyageTexts.kg(t.capacityKg)}',
                    ),
                  ],
                ),
              ),
              AppTag(
                label: myTrip.hidden ? 'Masqué' : t.status.label,
                tone: active ? AppTagTone.primary : AppTagTone.neutral,
              ),
            ],
          ),
          if (myTrip.pendingCount > 0) ...[
            const SizedBox(height: 8),
            Text(
              VoyageTexts.plural(myTrip.pendingCount, 'demande à traiter', 'demandes à traiter'),
              style: AppTextStyles.label.copyWith(color: context.colors.text),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: 'Voir',
                kind: AppButtonKind.secondary,
                small: true,
                icon: Icons.visibility_outlined,
                onPressed: () => context.push(AppRoutes.trip(t.id)),
              ),
              if (myTrip.editable)
                AppButton(
                  label: 'Modifier',
                  kind: AppButtonKind.secondary,
                  small: true,
                  icon: Icons.edit_outlined,
                  onPressed: () => context.push(AppRoutes.tripPublish(id: t.id)),
                ),
              if (active)
                AppButton(
                  label: 'Annuler le trajet',
                  kind: AppButtonKind.secondary,
                  small: true,
                  onPressed: () => TripActionsFlow.cancel(context, ref, t.id),
                ),
            ],
          ),
          for (final b in myTrip.bookings) BookingCard(key: ValueKey(b.id), booking: b, nested: true),
        ],
      ),
    );
  }
}
