import 'package:beninconnect/features/events/domain/entities/event_period.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:flutter/material.dart';

/// Filtres Ville et Période.
class EventFiltersRow extends StatelessWidget {
  const EventFiltersRow({
    super.key,
    required this.cities,
    required this.city,
    required this.period,
    required this.onCity,
    required this.onPeriod,
  });

  final List<String> cities;
  final String? city;
  final EventPeriod period;
  final ValueChanged<String?> onCity;
  final ValueChanged<EventPeriod> onPeriod;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: SelectField<String?>(
              label: 'Ville',
              value: city,
              options: [
                const SelectOption(value: null, label: 'Toutes les villes'),
                for (final c in cities) SelectOption(value: c, label: c),
              ],
              onChanged: onCity,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectField<EventPeriod>(
              label: 'Période',
              value: period,
              options: [for (final p in EventPeriod.values) SelectOption(value: p, label: p.label)],
              onChanged: onPeriod,
            ),
          ),
        ],
      ),
    );
  }
}
