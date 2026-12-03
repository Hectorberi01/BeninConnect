import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Prénom et nom côte à côte.
class RegisterNameFields extends StatelessWidget {
  const RegisterNameFields({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    this.firstNameError,
    this.lastNameError,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final String? firstNameError;
  final String? lastNameError;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTextField(
            controller: firstNameController,
            label: 'Prénom',
            error: firstNameError,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.givenName],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppTextField(
            controller: lastNameController,
            label: 'Nom',
            error: lastNameError,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.familyName],
          ),
        ),
      ],
    );
  }
}
