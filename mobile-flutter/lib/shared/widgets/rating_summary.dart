import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:flutter/material.dart';

/// Étoiles et « 4.5 (12) », ou « Nouveau » sans avis.
class RatingSummary extends StatelessWidget {
  const RatingSummary({super.key, required this.average, required this.count});

  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const MutedText('Nouveau');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StarRating(value: average),
        const SizedBox(width: 4),
        MutedText(ServiceTexts.rating(average, count)),
      ],
    );
  }
}
