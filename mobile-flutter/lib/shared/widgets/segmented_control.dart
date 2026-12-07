import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:flutter/material.dart';

/// Choix exclusif en segments (onglets de profil, thème…).
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({super.key, required this.options, required this.value, required this.onChanged});

  final List<SelectOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option.value == value,
                child: GestureDetector(
                  onTap: () => onChanged(option.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: option.value == value ? colors.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.control - 3),
                      boxShadow: option.value == value
                          ? AppShadows.depth(colors)
                          : null,
                    ),
                    child: Text(
                      option.label,
                      style: AppTextStyles.label.copyWith(
                        color: option.value == value ? colors.text : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
