import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:beninconnect/shared/widgets/top_highlight.dart';
import 'package:flutter/material.dart';

/// Carte en verre avec relief ; cliquable si onTap est fourni.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: colors.glassStrong,
        borderRadius: radius,
        border: Border.all(color: colors.glassBorder),
        boxShadow: AppShadows.depth(colors, 2),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            const TopHighlight(heightFactor: 0.2, opacity: 0.7),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
    return onTap == null
        ? card
        : PressableScale(onTap: onTap, pressedScale: 0.985, child: card);
  }
}
