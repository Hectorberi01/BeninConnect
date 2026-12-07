import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/country_field.dart';
import 'package:flutter/material.dart';

/// Pays et ville côte à côte, avec suggestions. Pays libre (liste non exhaustive) ;
/// une ville choisie remplit le pays s'il est vide.
class CountryCityFields extends StatelessWidget {
  const CountryCityFields({
    super.key,
    required this.countryController,
    required this.cityController,
    this.countryLabel = 'Pays',
    this.countryError,
    this.cityError,
  });

  final TextEditingController countryController;
  final TextEditingController cityController;
  final String countryLabel;
  final String? countryError;
  final String? cityError;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: CountryField(
            controller: countryController,
            label: countryLabel,
            error: countryError,
            checkKnown: false,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ListenableBuilder(
            listenable: countryController,
            builder: (context, _) => CityField(
              controller: cityController,
              placeholder: 'Lyon',
              error: cityError,
              country: Places.countryCode(countryController.text),
              onPick: (city) {
                if (countryController.text.trim().isEmpty) {
                  countryController.text = Places.countryName(city.country);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
