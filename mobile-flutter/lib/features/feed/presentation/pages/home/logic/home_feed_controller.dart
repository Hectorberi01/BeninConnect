import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/feed/di/feed_providers.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/logic/home_feed_state.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeFeedControllerProvider =
    NotifierProvider<HomeFeedController, HomeFeedState>(HomeFeedController.new);

/// Fil d'accueil : chargement, pagination, j'aime.
class HomeFeedController extends Notifier<HomeFeedState> {
  @override
  HomeFeedState build() {
    // Nouveau membre connecté : fil rechargé.
    final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(events.cancel);
    if (userId != null) Future.microtask(refresh);
    return const HomeFeedState();
  }

  /// Recharge la première page. Renvoie un message si l'actualisation échoue
  /// alors que des publications sont déjà affichées.
  Future<String?> refresh() async {
    if (state.posts.isEmpty) state = const HomeFeedState();
    final getFeed = ref.read(getFeedPageProvider);
    final getUsers = ref.read(getUsersByIdsProvider);
    try {
      final page = await getFeed(skip: 0);
      final authors = await getUsers(page.items.map((p) => p.authorId));
      final communities = await _communitiesOf(page.items, const {});
      if (!ref.mounted) return null;
      state = HomeFeedState(
        status: FeedStatus.ready,
        posts: page.items,
        authors: authors,
        communities: communities,
        hasMore: page.hasMore,
      );
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.posts.isEmpty) {
        state = HomeFeedState(status: FeedStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  Future<void> loadMore() async {
    if (state.status != FeedStatus.ready || !state.hasMore || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);
    final getFeed = ref.read(getFeedPageProvider);
    final getUsers = ref.read(getUsersByIdsProvider);
    try {
      final page = await getFeed(skip: state.posts.length);
      final known = state.posts.map((p) => p.id).toSet();
      final fresh = page.items.where((p) => !known.contains(p.id)).toList();
      final missingAuthors = fresh.map((p) => p.authorId).where((id) => !state.authors.containsKey(id));
      final authors = await getUsers(missingAuthors);
      final communities = await _communitiesOf(fresh, state.communities);
      if (!ref.mounted) return;
      state = state.copyWith(
        posts: [...state.posts, ...fresh],
        authors: {...state.authors, ...authors},
        communities: {...state.communities, ...communities},
        hasMore: page.hasMore && fresh.isNotEmpty,
        isLoadingMore: false,
      );
    } catch (_) {
      // Nouvel essai au prochain défilement.
      if (ref.mounted) state = state.copyWith(isLoadingMore: false);
    }
  }

  // Facultatif : sans les communautés, les publications s'affichent quand même.
  Future<Map<String, Community>> _communitiesOf(List<Post> posts, Map<String, Community> known) async {
    final ids = posts.map((p) => p.communityId).whereType<String>().where((id) => !known.containsKey(id));
    if (ids.isEmpty) return const {};
    try {
      return await ref.read(getCommunitiesByIdsProvider)(ids);
    } catch (_) {
      return const {};
    }
  }

  void _onPostEvent(PostEvent event) {
    if (event is PostCreated) {
      final me = ref.read(sessionControllerProvider).user;
      state = state.copyWith(
        posts: PostListPatcher.insertAtTop(state.posts, event.post),
        authors: me == null ? null : {...state.authors, me.id: me},
      );
      return;
    }
    state = state.copyWith(posts: PostListPatcher.apply(state.posts, event));
  }
}
