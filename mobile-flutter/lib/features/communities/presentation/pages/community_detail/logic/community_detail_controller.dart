import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_detail_state.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

final communityDetailControllerProvider = NotifierProvider.autoDispose
    .family<CommunityDetailController, CommunityDetailState, String>(CommunityDetailController.new);

/// Communauté, ses publications et ses membres (masqués aux non-membres d'une communauté privée).
class CommunityDetailController extends Notifier<CommunityDetailState> {
  CommunityDetailController(this.communityId);

  final String communityId;

  @override
  CommunityDetailState build() {
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(events.cancel);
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
    final getEvents = ref.read(getCommunityEventsProvider);
    try {
      final community = await getCommunity(communityId);
      var posts = const <Post>[];
      var members = const <CommunityMember>[];
      var authors = const <String, User>{};
      var events = const <CommunityEvent>[];
      if (!community.isRestrictedFor(userId)) {
        posts = await getPosts(communityId);
        members = await getMembers(communityId);
        authors = await getUsers(posts.map((p) => p.authorId));
        events = await getEvents(communityId).catchError((Object _) => const <CommunityEvent>[]);
      }
      if (!ref.mounted) return null;
      state = state.copyWith(
        status: LoadStatus.ready,
        community: community,
        posts: posts,
        members: members,
        authors: authors,
        events: events,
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

  /// Créateur et modérateurs : nouvelle couverture. Renvoie le message d'erreur éventuel.
  Future<String?> changeCover(CaptureSource source) async {
    final pickPhoto = ref.read(pickFramedPhotoProvider);
    final upload = ref.read(uploadImageProvider);
    final change = ref.read(changeCommunityCoverProvider);
    final communities = ref.read(communitiesControllerProvider.notifier);
    try {
      final photo = await pickPhoto(source, PhotoFrame.wide);
      if (photo == null || !ref.mounted) return null;
      state = state.copyWith(isUploadingCover: true);
      final updated = await change(communityId, await upload(photo));
      communities.replace(updated);
      if (ref.mounted) state = state.copyWith(community: updated, isUploadingCover: false);
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isUploadingCover: false);
      return 'Envoi de la photo impossible : ${AppException.messageOf(error)}';
    }
  }

  void selectTab(CommunityTab tab) => state = state.copyWith(tab: tab);

  void _onPostEvent(PostEvent event) {
    if (event is PostCreated) {
      if (event.post.communityId != communityId) return;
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
