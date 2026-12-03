import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_badge.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

/// Bouton rond de l'en-tête (recherche, notifications).
class HomeRoundButton extends StatelessWidget {
  const HomeRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.border),
              boxShadow: AppShadows.depth(colors),
            ),
            child: Icon(icon, size: 24, color: colors.text),
          ),
          if (badge > 0) Positioned(top: -4, right: -4, child: AppBadge(count: badge, max: 9)),
        ],
      ),
    );
  }
}
