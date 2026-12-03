import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Carte grisée pendant le premier chargement.
class PostSkeleton extends StatelessWidget {
  const PostSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final block = context.colors.surfaceVariant;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(8)),
        );
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: block, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [bar(140, 12), const SizedBox(height: 6), bar(80, 10)],
              ),
            ],
          ),
          const SizedBox(height: 14),
          bar(double.infinity, 12),
          const SizedBox(height: 6),
          bar(220, 12),
          const SizedBox(height: 14),
          bar(double.infinity, 180),
        ],
      ),
    );
  }
}
