import 'package:beninconnect/features/places/domain/entities/city.dart';
import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/shared/widgets/place_field.dart';
import 'package:flutter/material.dart';

/// Ville saisie librement, avec suggestions de la liste. country : limite les suggestions à ce pays.
class CityField extends StatelessWidget {
  const CityField({
    super.key,
    required this.controller,
    this.label = 'Ville',
    this.country,
    this.onPick,
    this.placeholder,
    this.error,
    this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String? country;
  final ValueChanged<City>? onPick;
  final String? placeholder;
  final String? error;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return PlaceField(
      controller: controller,
      label: label,
      placeholder: placeholder,
      error: error,
      hint: hint,
      autofillHint: AutofillHints.addressCity,
      suggestionsFor: (text) => [
        for (final city in Places.suggestCities(text, country: country))
          (
            label: country == null ? '${city.name} (${Places.countryName(city.country)})' : city.name,
            onTap: () {
              controller.value = TextEditingValue(
                text: city.name,
                selection: TextSelection.collapsed(offset: city.name.length),
              );
              onPick?.call(city);
            },
          ),
      ],
    );
  }
}
