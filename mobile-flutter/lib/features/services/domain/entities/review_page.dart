import 'package:beninconnect/features/services/domain/entities/service_review.dart';

class ReviewPage {
  const ReviewPage({required this.items, required this.total, this.nextCursor});

  final List<ServiceReview> items;
  final int total;
  final String? nextCursor;
}
