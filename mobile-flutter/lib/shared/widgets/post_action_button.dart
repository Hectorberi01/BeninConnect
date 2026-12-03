import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Action d'une publication : icône et compteur facultatif.
class PostActionButton extends StatelessWidget {
  const PostActionButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.count = 0,
    this.color,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? context.colors.text;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: foreground),
              if (count > 0) ...[
                const SizedBox(width: 5),
                Text('$count', style: AppTextStyles.label.copyWith(color: foreground)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
