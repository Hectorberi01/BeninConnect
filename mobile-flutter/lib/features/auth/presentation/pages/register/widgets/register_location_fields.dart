import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Pays de résidence et ville côte à côte.
class RegisterLocationFields extends StatelessWidget {
  const RegisterLocationFields({
    super.key,
    required this.countryController,
    required this.cityController,
    this.countryError,
    this.cityError,
  });

  final TextEditingController countryController;
  final TextEditingController cityController;
  final String? countryError;
  final String? cityError;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTextField(
            controller: countryController,
            label: 'Pays de résidence',
            placeholder: 'France',
            error: countryError,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.countryName],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppTextField(
            controller: cityController,
            label: 'Ville',
            placeholder: 'Lyon',
            error: cityError,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.addressCity],
          ),
        ),
      ],
    );
  }
}
