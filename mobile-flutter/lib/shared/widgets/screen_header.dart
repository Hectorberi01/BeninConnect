import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// En-tête d'écran : retour, titre, sous-titre et actions.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(4, MediaQuery.paddingOf(context).top + 6, 8, 10),
      decoration: BoxDecoration(
        color: colors.glassStrong,
        border: Border(bottom: BorderSide(color: colors.glassBorder)),
        boxShadow: AppShadows.depth(colors),
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: 'Retour',
              icon: Icon(Icons.arrow_back, color: colors.text),
              onPressed: onBack ?? () => _defaultBack(context),
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h3.copyWith(color: colors.text),
                ),
                if (subtitle != null) MutedText(subtitle!, maxLines: 1),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }

  // maybePop : laisse un PopScope demander confirmation (brouillon).
  void _defaultBack(BuildContext context) => Navigator.of(context).maybePop();
}
