import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Encadré d'information sur fond vert clair.
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colors.primaryDark),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}
