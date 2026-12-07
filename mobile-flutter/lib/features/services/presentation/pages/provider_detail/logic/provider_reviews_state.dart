import 'package:beninconnect/features/services/domain/entities/service_review.dart';

/// Avis affichés sur la fiche (première page reçue avec la fiche, puis « Voir plus »).
class ProviderReviewsState {
  const ProviderReviewsState({this.items = const [], this.total = 0, this.nextCursor, this.isLoadingMore = false});

  final List<ServiceReview> items;
  final int total;
  final String? nextCursor;
  final bool isLoadingMore;

  ProviderReviewsState copyWith({List<ServiceReview>? items, String? Function()? nextCursor, bool? isLoadingMore}) =>
      ProviderReviewsState(
        items: items ?? this.items,
        total: total,
        nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );
}
