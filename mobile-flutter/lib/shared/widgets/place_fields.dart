import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/country_field.dart';
import 'package:flutter/material.dart';

/// Ville et pays côte à côte ; choisir une ville de la liste remplit le pays.
class PlaceFields extends StatelessWidget {
  const PlaceFields({
    super.key,
    required this.label,
    required this.city,
    required this.country,
    this.cityPlaceholder = 'Ville',
    this.countryPlaceholder,
  });

  final String label;
  final TextEditingController city;
  final TextEditingController country;
  final String cityPlaceholder;
  final String? countryPlaceholder;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: country,
            builder: (context, _) => CityField(
              controller: city,
              label: label,
              placeholder: cityPlaceholder,
              country: Places.countryCode(country.text),
              onPick: (picked) => country.text = Places.countryName(picked.country),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: CountryField(controller: country)),
      ],
    );
  }
}
