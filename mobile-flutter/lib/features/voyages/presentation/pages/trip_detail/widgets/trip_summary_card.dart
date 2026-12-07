import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_hidden_reason.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_status.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_detail/widgets/info_pill.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/trip_route.dart';
import 'package:flutter/material.dart';

/// Itinéraire, date, kilos, prix, colis acceptés, zones de remise et informations.
class TripSummaryCard extends StatelessWidget {
  const TripSummaryCard({super.key, required this.detail});

  final TripDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = detail.trip;
    final body = AppTextStyles.body.copyWith(color: colors.text);
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripRoute(fromCity: t.fromCity, toCity: t.toCity, big: true),
          const SizedBox(height: 4),
          MutedText(VoyageTexts.countries(t.fromCountry, t.toCountry)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              InfoPill(icon: Icons.calendar_today_outlined, label: TripDay.format(t.departureDate, withYear: true)),
              InfoPill(
                icon: Icons.luggage_outlined,
                label: '${VoyageTexts.kg(t.remainingKg)} sur ${VoyageTexts.kg(t.capacityKg)}',
              ),
              InfoPill(icon: Icons.payments_outlined, label: VoyageTexts.price(t.pricePerKg, t.currency)),
              if (t.status != TripStatus.open) AppTag(label: t.status.label, tone: AppTagTone.neutral),
            ],
          ),
          const SizedBox(height: 14),
          Text('Colis acceptés', style: AppTextStyles.label.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final c in t.acceptedCategories) AppTag(label: c.label, tone: AppTagTone.neutral)],
          ),
          if (detail.dropOffZones case final zones?) ...[
            const SizedBox(height: 12),
            const MutedText('Zones de remise'),
            Text(zones, style: body),
          ],
          if (detail.notes case final notes?) ...[
            const SizedBox(height: 12),
            const MutedText('Informations'),
            Text(notes, style: body),
          ],
          if (detail.hiddenReason != TripHiddenReason.none)
            const NoticeBox(
              icon: Icons.visibility_off_outlined,
              text: 'Ce trajet est masqué par la modération : il n’apparaît plus dans les recherches.',
            ),
        ],
      ),
    );
  }
}
