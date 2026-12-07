import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// État de l'éditeur de publication.
class PostEditorState {
  const PostEditorState({
    this.status = LoadStatus.loading,
    this.original,
    this.communityId,
    this.visibility = PostVisibility.public,
    this.photos = const [],
    this.video,
    this.communities = const [],
    this.chosenMentions = const [],
    this.isPreparingVideo = false,
    this.isPublishing = false,
    this.uploadLabel,
    this.error,
  });

  final LoadStatus status;

  /// Publication modifiée (null en création).
  final Post? original;
  final String? communityId;
  final PostVisibility visibility;
  final List<EditorPhoto> photos;
  final EditorVideo? video;

  /// Communautés où publier (création seulement).
  final List<Community> communities;
  final List<MentionTarget> chosenMentions;

  /// Compression de la vidéo choisie.
  final bool isPreparingVideo;
  final bool isPublishing;

  /// « Envoi des photos… 2/3 », « Envoi de la vidéo… 40 % ».
  final String? uploadLabel;
  final String? error;

  bool get isBusy => isPublishing || isPreparingVideo;

  PostEditorState copyWith({
    LoadStatus? status,
    Post? original,
    String? Function()? communityId,
    PostVisibility? visibility,
    List<EditorPhoto>? photos,
    EditorVideo? Function()? video,
    List<Community>? communities,
    List<MentionTarget>? chosenMentions,
    bool? isPreparingVideo,
    bool? isPublishing,
    String? Function()? uploadLabel,
    String? error,
  }) {
    return PostEditorState(
      status: status ?? this.status,
      original: original ?? this.original,
      communityId: communityId == null ? this.communityId : communityId(),
      visibility: visibility ?? this.visibility,
      photos: photos ?? this.photos,
      video: video == null ? this.video : video(),
      communities: communities ?? this.communities,
      chosenMentions: chosenMentions ?? this.chosenMentions,
      isPreparingVideo: isPreparingVideo ?? this.isPreparingVideo,
      isPublishing: isPublishing ?? this.isPublishing,
      uploadLabel: uploadLabel == null ? this.uploadLabel : uploadLabel(),
      error: error,
    );
  }
}
