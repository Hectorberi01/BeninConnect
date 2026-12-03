import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

/// Option d'une rangée de filtres ; value null = « Toutes ».
class FilterChipOption<T> {
  const FilterChipOption({required this.value, required this.label});

  final T? value;
  final String label;
}

/// Rangée horizontale de puces de filtre (une seule sélectionnée).
class FilterChipRow<T> extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<FilterChipOption<T>> options;
  final T? selected;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final option = options[i];
          final active = option.value == selected;
          return PressableScale(
            onTap: () => onSelected(option.value),
            pressedScale: 0.96,
            semanticLabel: option.label,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                gradient: active ? LinearGradient(colors: [colors.primaryTop, colors.primary]) : null,
                color: active ? null : colors.glassStrong,
                border: Border.all(color: active ? Colors.transparent : colors.glassBorder),
                boxShadow: active ? AppShadows.glow(colors.primaryGlow, 8) : AppShadows.depth(colors),
              ),
              child: Text(
                option.label,
                style: AppTextStyles.label.copyWith(color: active ? colors.onPrimary : colors.text),
              ),
            ),
          );
        },
      ),
    );
  }
}
