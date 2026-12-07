import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// « Voir les réponses » sous un commentaire.
class RepliesToggleRow extends StatelessWidget {
  const RepliesToggleRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(64, 6, 16, 6),
        child: Row(
          children: [
            Container(width: 24, height: 1, color: colors.border),
            const SizedBox(width: 10),
            Text(label, style: AppTextStyles.label.copyWith(fontSize: 12, color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
