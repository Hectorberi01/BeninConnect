import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Publications, communautés et j'aime reçus.
class ProfileStatsCard extends StatelessWidget {
  const ProfileStatsCard({super.key, required this.posts, required this.communities, required this.likes});

  final int posts;
  final int communities;
  final int likes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget stat(int value, String label) => Expanded(
          child: Column(
            children: [
              Text('$value', style: AppTextStyles.h3.copyWith(color: colors.text)),
              MutedText(label),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: colors.glassStrong,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.glassBorder),
        boxShadow: AppShadows.depth(colors, 2),
      ),
      child: Row(
        children: [
          stat(posts, 'Publications'),
          stat(communities, 'Communautés'),
          stat(likes, "J'aime reçus"),
        ],
      ),
    );
  }
}
