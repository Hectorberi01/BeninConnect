import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/country_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:beninconnect/shared/widgets/switch_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Étape 2 : ville, pays, code postal, déplacement et accueil.
class ZoneStep extends StatelessWidget {
  const ZoneStep({
    super.key,
    required this.city,
    required this.country,
    required this.postalCode,
    required this.countryCode,
    required this.cityOutsideList,
    required this.radiusKm,
    required this.atHome,
    required this.premises,
    required this.onRadius,
    required this.onAtHome,
    required this.onPremises,
  });

  final TextEditingController city;
  final TextEditingController country;
  final TextEditingController postalCode;
  final String? countryCode;
  final bool cityOutsideList;
  final int radiusKm;
  final bool atHome;
  final bool premises;
  final ValueChanged<int> onRadius;
  final ValueChanged<bool> onAtHome;
  final ValueChanged<bool> onPremises;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CityField(
                controller: city,
                label: 'Votre ville',
                country: countryCode,
                onPick: (picked) => country.text = Places.countryName(picked.country),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: CountryField(controller: country)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MutedText(
            cityOutsideList
                ? 'Ville hors liste : la recherche par distance se base sur la ville principale du pays.'
                : 'Seule la ville est affichée aux membres.',
          ),
        ),
        AppTextField(
          controller: postalCode,
          label: 'Code postal (facultatif)',
          keyboardType: TextInputType.number,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z ]'))],
        ),
        SwitchRow(
          icon: Icons.directions_car_outlined,
          label: 'Je me déplace chez le client',
          value: atHome,
          onChanged: onAtHome,
        ),
        if (atHome) ...[
          const SizedBox(height: 12),
          SelectField<int>(
            label: 'Distance maximale',
            value: radiusKm,
            options: [for (final km in ProviderFormRules.radii) SelectOption(value: km, label: '$km km')],
            onChanged: onRadius,
          ),
        ],
        SwitchRow(
          icon: Icons.storefront_outlined,
          label: 'Je reçois chez moi ou dans mon local',
          value: premises,
          onChanged: onPremises,
        ),
      ],
    );
  }
}
