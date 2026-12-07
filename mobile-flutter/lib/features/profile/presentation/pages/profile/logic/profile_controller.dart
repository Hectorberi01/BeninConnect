import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/moderation/di/moderation_providers.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/profile/di/profile_providers.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_posts_tab.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_state.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

final profileControllerProvider =
    NotifierProvider.autoDispose.family<ProfileController, ProfileState, String>(ProfileController.new);

/// Profil d'un membre (ou le mien) : publications, communautés, photos.
class ProfileController extends Notifier<ProfileState> {
  ProfileController(this.userId);

  final String userId;

  bool get _isMe => ref.read(sessionControllerProvider).user?.id == userId;

  @override
  ProfileState build() {
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(events.cancel);
    Future.microtask(load);
    return const ProfileState();
  }

  /// Renvoie un message si le rechargement échoue alors que la page est affichée.
  Future<String?> load() async {
    if (!ref.mounted) return null;
    final me = ref.read(sessionControllerProvider).user;
    if (me == null) return null;
    final getUser = ref.read(getUserProvider);
    final getPosts = ref.read(getAuthorPostsProvider);
    final getCommunities = ref.read(getMemberCommunitiesProvider);
    try {
      final user = _isMe ? me : await getUser(userId);
      final posts = await getPosts(userId);
      final communities = await getCommunities(userId);
      final blocked = !_isMe && await _isBlocked();
      if (!ref.mounted) return null;
      state = state.copyWith(
        status: LoadStatus.ready,
        user: user,
        posts: posts,
        communities: communities,
        isBlocked: blocked,
        savedPosts: () => null,
      );
      if (state.tab == ProfilePostsTab.saved) await _loadSaved();
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.user == null) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  Future<bool> _isBlocked() async {
    try {
      final blocked = await ref.read(getBlockedMembersProvider)();
      return blocked.any((u) => u.id == userId);
    } catch (_) {
      return false;
    }
  }

  void selectTab(ProfilePostsTab tab) {
    state = state.copyWith(tab: tab);
    if (tab == ProfilePostsTab.saved && state.savedPosts == null) _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final posts = await ref.read(getSavedPostsProvider)();
      if (ref.mounted) state = state.copyWith(savedPosts: () => posts);
    } catch (_) {
      if (ref.mounted) state = state.copyWith(savedPosts: () => const []);
    }
  }

  void setBlocked(bool blocked) => state = state.copyWith(isBlocked: blocked);

  /// Photo de profil ou de couverture changée sans passer par « Modifier le profil ».
  /// Null si annulé.
  Future<ActionOutcome?> changeImage(ProfileImageKind kind, ProfileImageAction action) async {
    final me = ref.read(sessionControllerProvider).user;
    if (me == null || state.changingImage != null) return null;
    final pickAndUpload = ref.read(pickAndUploadPhotoProvider);
    final update = ref.read(updateProfileProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    void busy() => state = state.copyWith(changingImage: () => kind);
    try {
      String? path;
      switch (action) {
        case ProfileImageAction.remove:
          busy();
          path = '';
        case ProfileImageAction.library || ProfileImageAction.camera:
          final source = action == ProfileImageAction.camera ? CaptureSource.camera : CaptureSource.library;
          path = await pickAndUpload(
            source,
            kind == ProfileImageKind.avatar ? PhotoFrame.square : PhotoFrame.wide,
            onPicked: busy,
          );
        case ProfileImageAction.view || ProfileImageAction.presets:
          return null;
      }
      if (path == null) return null;
      final request = kind == ProfileImageKind.avatar
          ? ProfileUpdate.of(me).withImages(avatarImage: path)
          : ProfileUpdate.of(me).withImages(coverImage: path);
      final updated = await update(request);
      await session.replaceUser(updated);
      if (ref.mounted) state = state.copyWith(user: updated, changingImage: () => null);
      return ActionOutcome.success(kind.successMessage);
    } catch (error) {
      if (ref.mounted) state = state.copyWith(changingImage: () => null);
      return ActionOutcome.failure('Envoi de la photo impossible : ${AppException.messageOf(error)}');
    }
  }

  void _onPostEvent(PostEvent event) {
    if (event is PostCreated) {
      if (event.post.authorId != userId) return;
      state = state.copyWith(posts: PostListPatcher.insertAtTop(state.posts, event.post));
      return;
    }
    final saved = state.savedPosts;
    state = state.copyWith(
      posts: PostListPatcher.apply(state.posts, event),
      savedPosts: saved == null ? null : () => PostListPatcher.apply(saved, event),
    );
  }
}
