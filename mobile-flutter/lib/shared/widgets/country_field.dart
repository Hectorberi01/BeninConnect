import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/shared/widgets/place_field.dart';
import 'package:flutter/material.dart';

/// Pays saisi librement, avec suggestions. checkKnown : erreur si le pays n'est pas dans la liste.
class CountryField extends StatelessWidget {
  const CountryField({
    super.key,
    required this.controller,
    this.label = 'Pays',
    this.placeholder = 'France',
    this.error,
    this.checkKnown = true,
  });

  final TextEditingController controller;
  final String label;
  final String placeholder;
  final String? error;
  final bool checkKnown;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => PlaceField(
        controller: controller,
        label: label,
        placeholder: placeholder,
        error: error ?? (checkKnown ? Places.countryError(controller.text) : null),
        autofillHint: AutofillHints.countryName,
        suggestionsFor: (text) => [
          for (final name in Places.suggestCountries(text))
            (
              label: name,
              onTap: () => controller.value = TextEditingValue(
                text: name,
                selection: TextSelection.collapsed(offset: name.length),
              ),
            ),
        ],
      ),
    );
  }
}
