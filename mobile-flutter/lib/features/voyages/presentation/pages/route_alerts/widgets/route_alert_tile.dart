import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Alerte : itinéraire, date limite, suppression.
class RouteAlertTile extends StatelessWidget {
  const RouteAlertTile({super.key, required this.alert, required this.onDelete});

  final RouteAlert alert;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final from = VoyageTexts.place(TripPlace(country: a.fromCountry, city: a.fromCity));
    final to = VoyageTexts.place(TripPlace(country: a.toCountry, city: a.toCity));
    final before = a.before;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$from → $to', style: AppTextStyles.label.copyWith(color: context.colors.text)),
                MutedText(before == null ? 'Toutes dates' : 'Départs jusqu’au ${TripDay.short(before)}'),
              ],
            ),
          ),
          IconButton(tooltip: 'Supprimer l’alerte', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
        ],
      ),
    );
  }
}
