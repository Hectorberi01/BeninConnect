import 'package:beninconnect/features/voyages/domain/entities/voyage_review.dart';

class VoyageReviewPage {
  const VoyageReviewPage({required this.items, required this.ratingAverage, required this.ratingCount});

  final List<VoyageReview> items;
  final double ratingAverage;
  final int ratingCount;
}
