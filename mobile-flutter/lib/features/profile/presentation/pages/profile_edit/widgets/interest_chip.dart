import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Centre d'intérêt sélectionnable.
class InterestChip extends StatelessWidget {
  const InterestChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: selected ? colors.primary : colors.border),
          ),
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(color: selected ? colors.onPrimary : colors.text),
          ),
        ),
      ),
    );
  }
}
