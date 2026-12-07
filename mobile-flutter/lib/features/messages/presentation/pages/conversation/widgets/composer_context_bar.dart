import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Au-dessus de la saisie : message modifié ou cité, avec annulation.
class ComposerContextBar extends StatelessWidget {
  const ComposerContextBar({
    super.key,
    required this.icon,
    required this.title,
    required this.excerpt,
    required this.cancelLabel,
    required this.onCancel,
  });

  final IconData icon;
  final String title;
  final String excerpt;
  final String cancelLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(border: Border(left: BorderSide(color: colors.primary, width: 3))),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.label.copyWith(color: colors.primary)),
                MutedText(excerpt, maxLines: 1),
              ],
            ),
          ),
          IconButton(tooltip: cancelLabel, icon: const Icon(Icons.close), onPressed: onCancel),
        ],
      ),
    );
  }
}
