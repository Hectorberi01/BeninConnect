import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_review.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:flutter/material.dart';

/// 5 derniers avis des expéditeurs sur le voyageur.
class TravelerReviews extends StatelessWidget {
  const TravelerReviews({super.key, required this.reviews});

  final List<VoyageReview> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(title: 'Avis des expéditeurs'),
        for (final r in reviews)
          AppCard(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StarRating(value: r.rating.toDouble()),
                    const SizedBox(width: 8),
                    Expanded(child: MutedText('${r.author.name} · ${DateFormatter.relative(r.createdAt)}')),
                  ],
                ),
                if (r.comment case final comment?) ...[
                  const SizedBox(height: 6),
                  Text(comment, style: AppTextStyles.body.copyWith(color: context.colors.text)),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
