import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/day_picker_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/place_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Étape 1 : villes, pays, date de départ, kilos disponibles.
class RouteStep extends StatelessWidget {
  const RouteStep({
    super.key,
    required this.fromCity,
    required this.fromCountry,
    required this.toCity,
    required this.toCountry,
    required this.capacity,
    required this.date,
    required this.maxDays,
    required this.sameCity,
    required this.dateError,
    required this.capacityError,
    required this.onDate,
  });

  final TextEditingController fromCity;
  final TextEditingController fromCountry;
  final TextEditingController toCity;
  final TextEditingController toCountry;
  final TextEditingController capacity;
  final DateTime? date;
  final int maxDays;
  final bool sameCity;
  final String? dateError;
  final String? capacityError;
  final ValueChanged<DateTime?> onDate;

  @override
  Widget build(BuildContext context) {
    final today = TripDay.today();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Votre voyage', style: AppTextStyles.h3.copyWith(color: context.colors.text)),
        const SizedBox(height: 12),
        PlaceFields(label: 'Ville de départ', city: fromCity, country: fromCountry, cityPlaceholder: 'Paris'),
        PlaceFields(label: 'Ville d’arrivée', city: toCity, country: toCountry, cityPlaceholder: 'Cotonou'),
        if (sameCity)
          const Padding(padding: EdgeInsets.only(bottom: 8), child: MutedText('Choisissez deux villes différentes.')),
        DayPickerField(
          label: 'Date de départ',
          value: date,
          firstDate: today,
          lastDate: today.add(Duration(days: maxDays)),
          clearable: false,
          error: dateError,
          onChanged: onDate,
        ),
        AppTextField(
          controller: capacity,
          label: 'Kilos disponibles',
          placeholder: 'Ex. 8',
          error: capacityError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
        ),
      ],
    );
  }
}
