import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Pastille rouge de compteur (99+ au-delà).
class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.count, this.max = 99});

  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.surface, width: 1.5),
        boxShadow: AppShadows.glow(colors.error, 6),
      ),
      alignment: Alignment.center,
      child: Text(
        count > max ? '$max+' : '$count',
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}
