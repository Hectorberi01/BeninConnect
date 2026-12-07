import 'package:beninconnect/features/places/domain/rules/place_text.dart';
import 'package:flutter/services.dart';

/// Met la première lettre en majuscule pendant la saisie.
class CapitalizeFirstFormatter extends TextInputFormatter {
  const CapitalizeFirstFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: PlaceText.capitalizeFirst(newValue.text));
}
