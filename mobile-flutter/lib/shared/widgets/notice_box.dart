import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Encadré d'information discret (fond gris). child remplace le texte s'il est fourni.
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, this.icon = Icons.info_outline, this.text, this.child})
      : assert(text != null || child != null);

  final IconData icon;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colors.textSecondary),
          const SizedBox(width: 8),
          Expanded(child: child ?? MutedText(text!)),
        ],
      ),
    );
  }
}
