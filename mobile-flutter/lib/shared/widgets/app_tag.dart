import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

enum AppTagTone { primary, warning, neutral }

/// Étiquette arrondie (catégorie, rôle, visibilité).
class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.label, this.tone = AppTagTone.primary});

  final String label;
  final AppTagTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      AppTagTone.primary => (colors.primaryLight, colors.primaryDark),
      AppTagTone.warning => (colors.warningLight, colors.warning),
      AppTagTone.neutral => (colors.surfaceVariant, colors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: AppTextStyles.label.copyWith(fontSize: 12, color: foreground)),
    );
  }
}
