import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_detail_state.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:beninconnect/features/feed/di/feed_providers.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final communityDetailControllerProvider = NotifierProvider.autoDispose
    .family<CommunityDetailController, CommunityDetailState, String>(CommunityDetailController.new);

/// Communauté, ses publications et ses membres (masqués aux non-membres d'une communauté privée).
class CommunityDetailController extends Notifier<CommunityDetailState> {
  CommunityDetailController(this.communityId);

  final String communityId;

  @override
  CommunityDetailState build() {
    Future.microtask(load);
    return const CommunityDetailState();
  }

  /// Renvoie un message si le rechargement échoue alors que la page est affichée.
  Future<String?> load() async {
    if (!ref.mounted) return null;
    final userId = ref.read(sessionControllerProvider).user?.id;
    if (userId == null) return null;
    final getCommunity = ref.read(getCommunityProvider);
    final getPosts = ref.read(getCommunityPostsProvider);
    final getMembers = ref.read(getCommunityMembersProvider);
    final getUsers = ref.read(getUsersByIdsProvider);
    try {
      final community = await getCommunity(communityId);
      var posts = const <Post>[];
      var members = const <CommunityMember>[];
      var authors = const <String, User>{};
      if (!community.isRestrictedFor(userId)) {
        posts = await getPosts(communityId);
        members = await getMembers(communityId);
        authors = await getUsers(posts.map((p) => p.authorId));
      }
      if (!ref.mounted) return null;
      state = state.copyWith(
        status: LoadStatus.ready,
        community: community,
        posts: posts,
        members: members,
        authors: authors,
      );
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.community == null) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  void selectTab(CommunityTab tab) => state = state.copyWith(tab: tab);

  /// J'aime optimiste ; annulé si l'API refuse. Renvoie le message d'erreur éventuel.
  Future<String?> toggleLike(Post post) async {
    final userId = ref.read(sessionControllerProvider).user?.id;
    if (userId == null) return null;
    final toggle = ref.read(togglePostLikeProvider);
    _replace(post.toggleLikeBy(userId));
    try {
      final updated = await toggle(post.id);
      if (ref.mounted) _replace(updated);
      return null;
    } catch (error) {
      if (ref.mounted) _replace(post);
      return AppException.messageOf(error);
    }
  }

  void _replace(Post post) =>
      state = state.copyWith(posts: [for (final p in state.posts) p.id == post.id ? post : p]);
}
