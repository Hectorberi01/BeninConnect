import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Contenu d'une publication à créer ou modifier (médias déjà envoyés).
class PostDraft {
  const PostDraft({
    required this.content,
    required this.visibility,
    this.communityId,
    this.imagePath,
    this.videoPath,
    this.images = const [],
    this.mentionIds = const [],
  });

  final String content;
  final PostVisibility visibility;

  /// Ignoré en modification : la communauté ne change pas.
  final String? communityId;

  /// Première photo, ou miniature de la vidéo.
  final String? imagePath;
  final String? videoPath;
  final List<String> images;
  final List<String> mentionIds;
}
