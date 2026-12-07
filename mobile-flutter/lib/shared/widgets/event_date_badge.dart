import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:flutter/material.dart';

/// Pastille « 12 / DÉC » posée sur l'image d'un événement.
class EventDateBadge extends StatelessWidget {
  const EventDateBadge({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.glassStrong,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.glassBorder),
        boxShadow: AppShadows.depth(colors, 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.toLocal().day}',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.primary),
          ),
          Text(
            DateFormatter.monthBadge(date),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
