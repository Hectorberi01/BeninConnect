import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_search_filter.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/day_picker_field.dart';
import 'package:beninconnect/shared/widgets/place_fields.dart';
import 'package:beninconnect/shared/widgets/toggle_chip.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Proposer / mes voyages, départ, arrivée, date limite, type de colis.
class TripFiltersPanel extends StatelessWidget {
  const TripFiltersPanel({
    super.key,
    required this.filter,
    required this.fromCity,
    required this.fromCountry,
    required this.toCity,
    required this.toCountry,
    required this.onBefore,
    required this.onCategory,
  });

  final TripSearchFilter filter;
  final TextEditingController fromCity;
  final TextEditingController fromCountry;
  final TextEditingController toCity;
  final TextEditingController toCountry;
  final ValueChanged<DateTime?> onBefore;
  final ValueChanged<ParcelCategory?> onCategory;

  @override
  Widget build(BuildContext context) {
    final today = TripDay.today();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Proposer mes kilos',
                  icon: Icons.flight_takeoff,
                  small: true,
                  onPressed: () => context.push(AppRoutes.tripPublish()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  label: 'Mes voyages et envois',
                  icon: Icons.luggage_outlined,
                  kind: AppButtonKind.secondary,
                  small: true,
                  onPressed: () => context.push(AppRoutes.voyagesMine()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PlaceFields(label: 'Départ', city: fromCity, country: fromCountry),
          PlaceFields(label: 'Arrivée', city: toCity, country: toCountry),
          DayPickerField(
            label: 'Départ avant le (facultatif)',
            value: filter.before,
            firstDate: today,
            lastDate: today.add(const Duration(days: 365)),
            onChanged: onBefore,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ToggleChip(label: 'Tout type de colis', selected: filter.category == null, onTap: () => onCategory(null)),
                for (final c in ParcelCategory.values) ...[
                  const SizedBox(width: 8),
                  ToggleChip(label: c.label, selected: filter.category == c, onTap: () => onCategory(c)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
