import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';
import 'package:beninconnect/features/posts/domain/entities/post_rules.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/posts/domain/social_text/mention_editing.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_actions.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_args.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_state.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postEditorControllerProvider = NotifierProvider.autoDispose
    .family<PostEditorController, PostEditorState, PostEditorArgs>(PostEditorController.new);

/// Création ou modification d'une publication : texte, photos, vidéo, communauté, visibilité.
class PostEditorController extends Notifier<PostEditorState> {
  PostEditorController(this.args);

  final PostEditorArgs args;

  @override
  PostEditorState build() {
    Future.microtask(load);
    return PostEditorState(communityId: args.communityId);
  }

  Future<void> load() async {
    final userId = ref.read(sessionControllerProvider).user?.id;
    if (userId == null || !ref.mounted) return;
    try {
      final editId = args.editPostId;
      if (editId == null) {
        final communities = await ref.read(getMemberCommunitiesProvider)(userId);
        if (ref.mounted) state = state.copyWith(status: LoadStatus.ready, communities: communities);
        return;
      }
      final post = await ref.read(getPostProvider)(editId);
      final mentioned = await ref.read(getUsersByIdsProvider)(post.mentionIds);
      if (!ref.mounted) return;
      state = state.copyWith(
        status: LoadStatus.ready,
        original: post,
        communityId: () => post.communityId,
        visibility: post.visibility,
        photos: [for (final path in post.photos) RemotePhoto(path)],
        video: () => post.hasVideo ? RemoteVideo(path: post.videoPath!, thumbnailPath: post.imagePath) : null,
        chosenMentions: [for (final u in mentioned.values) (id: u.id, displayName: u.displayName)],
      );
    } catch (error) {
      if (ref.mounted) state = state.copyWith(status: LoadStatus.failure, error: AppException.messageOf(error));
    }
  }

  int get remainingPhotos => PostRules.maxPhotos - state.photos.length;

  /// Photos de la galerie ou de l'appareil photo ; remplacent la vidéo.
  Future<void> addPhotos(CaptureSource source) async {
    try {
      final picked = source == CaptureSource.camera
          ? [?await ref.read(takePhotoProvider)()]
          : await ref.read(pickPhotosProvider)(limit: remainingPhotos);
      if (picked.isEmpty || !ref.mounted) return;
      state = state.copyWith(
        photos: [...state.photos, ...picked.map(DevicePhoto.new)].take(PostRules.maxPhotos).toList(),
        video: () => null,
      );
    } catch (error) {
      if (ref.mounted) state = state.copyWith(error: AppException.messageOf(error));
    }
  }

  void removePhoto(EditorPhoto photo) =>
      state = state.copyWith(photos: state.photos.where((p) => p != photo).toList());

  /// Vidéo compressée (60 s au plus) ; remplace les photos.
  Future<void> chooseVideo(CaptureSource source) async {
    state = state.copyWith(isPreparingVideo: true);
    try {
      final video = await ref.read(pickVideoProvider)(source);
      if (!ref.mounted) return;
      state = video == null
          ? state.copyWith(isPreparingVideo: false)
          : state.copyWith(isPreparingVideo: false, video: () => DeviceVideo(video), photos: const []);
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isPreparingVideo: false, error: AppException.messageOf(error));
    }
  }

  void removeVideo() => state = state.copyWith(video: () => null);

  /// Sans communauté, « Membres de la communauté » n'a plus de sens.
  void setCommunity(String? communityId) => state = state.copyWith(
        communityId: () => communityId,
        visibility: communityId == null && state.visibility == PostVisibility.communityMembers
            ? PostVisibility.public
            : null,
      );

  void setVisibility(PostVisibility visibility) => state = state.copyWith(visibility: visibility);

  void addMention(MentionTarget member) {
    if (state.chosenMentions.any((m) => m.id == member.id)) return;
    state = state.copyWith(chosenMentions: [...state.chosenMentions, member]);
  }

  /// Envoie les médias puis la publication ; renvoie la publication en ligne.
  Future<Post?> publish(String content) async {
    if (state.isBusy) return null;
    final error = PostRules.validate(content, state.visibility, state.communityId);
    if (error != null) {
      state = state.copyWith(error: error);
      return null;
    }
    state = state.copyWith(isPublishing: true);
    final uploadImage = ref.read(uploadImageProvider);
    final uploadVideo = ref.read(uploadVideoProvider);
    final actions = ref.read(postActionsProvider);

    String? imagePath;
    String? videoPath;
    final paths = <String>[];
    try {
      switch (state.video) {
        case DeviceVideo(:final video):
          final thumbnail = video.thumbnailPath;
          if (thumbnail != null) {
            imagePath = await uploadImage(LocalPhoto(path: thumbnail, mimeType: 'image/jpeg', fileName: 'miniature.jpg'));
          }
          videoPath = await uploadVideo(video, onProgress: (ratio) => _label('Envoi de la vidéo… ${(ratio * 100).round()} %'));
        case RemoteVideo(:final path, :final thumbnailPath):
          videoPath = path;
          imagePath = thumbnailPath;
        case null:
          final photos = state.photos;
          for (final (i, photo) in photos.indexed) {
            if (photos.length > 1) _label('Envoi des photos… ${i + 1}/${photos.length}');
            paths.add(switch (photo) {
              RemotePhoto(:final path) => path,
              DevicePhoto(:final photo) => await uploadImage(photo),
            });
          }
          imagePath = paths.firstOrNull;
      }
    } catch (error) {
      if (ref.mounted) {
        final what = videoPath == null && state.video != null ? 'Envoi de la vidéo' : 'Envoi de la photo';
        state = state.copyWith(
          isPublishing: false,
          uploadLabel: () => null,
          error: '$what impossible : ${AppException.messageOf(error)}',
        );
      }
      return null;
    }

    final draft = PostDraft(
      content: content.trim(),
      visibility: state.visibility,
      communityId: state.communityId,
      imagePath: imagePath,
      videoPath: videoPath,
      images: paths,
      mentionIds: MentionEditing.keptIds(content, state.chosenMentions),
    );
    try {
      final editId = args.editPostId;
      final post = editId == null
          ? await ref.read(createPostProvider)(draft)
          : await ref.read(updatePostProvider)(editId, draft);
      editId == null ? actions.publishCreated(post) : actions.publish(post);
      if (ref.mounted) state = state.copyWith(isPublishing: false, uploadLabel: () => null);
      return post;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isPublishing: false, uploadLabel: () => null, error: AppException.messageOf(error));
      }
      return null;
    }
  }

  void _label(String label) {
    if (ref.mounted) state = state.copyWith(uploadLabel: () => label);
  }
}
