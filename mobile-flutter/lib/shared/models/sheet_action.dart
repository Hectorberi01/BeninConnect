import 'package:flutter/widgets.dart';

/// Choix d'une feuille d'actions.
class SheetAction<T> {
  const SheetAction({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.destructive = false,
    this.selected = false,
  });

  final T value;
  final String label;
  final String? description;
  final IconData? icon;
  final bool destructive;

  /// Choix actuel (coche).
  final bool selected;
}
