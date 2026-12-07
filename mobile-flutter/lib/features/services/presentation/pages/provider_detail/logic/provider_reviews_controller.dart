import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/service_review.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/logic/provider_reviews_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final providerReviewsControllerProvider = NotifierProvider.autoDispose
    .family<ProviderReviewsController, ProviderReviewsState, String>(ProviderReviewsController.new);

/// Avis d'un prestataire : pages suivantes et réponse du prestataire.
class ProviderReviewsController extends Notifier<ProviderReviewsState> {
  ProviderReviewsController(this.providerId);

  final String providerId;

  @override
  ProviderReviewsState build() {
    final reviews = ref.watch(providerDetailProvider(providerId)).value?.reviews;
    if (reviews == null) return const ProviderReviewsState();
    return ProviderReviewsState(items: reviews.items, total: reviews.total, nextCursor: reviews.nextCursor);
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref.read(getProviderReviewsProvider)(providerId, cursor: cursor);
      if (!ref.mounted) return;
      state = state.copyWith(items: [...state.items, ...page.items], nextCursor: () => page.nextCursor, isLoadingMore: false);
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<ActionOutcome> reply(ServiceReview review, String text) async {
    try {
      await ref.read(replyServiceReviewProvider)(review.id, text);
      if (ref.mounted) {
        state = state.copyWith(
          items: [
            for (final r in state.items)
              if (r.id == review.id)
                ServiceReview(
                  id: r.id,
                  authorName: r.authorName,
                  rating: r.rating,
                  comment: r.comment,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                  providerReply: text,
                )
              else
                r,
          ],
        );
      }
      return const ActionOutcome.success('Réponse publiée.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
