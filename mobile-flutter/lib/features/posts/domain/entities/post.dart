import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Publication du fil.
class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.communityId,
    required this.content,
    required this.imagePath,
    required this.createdAt,
    required this.visibility,
    required this.likedBy,
    required this.commentCount,
    required this.shareCount,
    this.editedAt,
    this.videoPath,
    this.images = const [],
    this.mentionIds = const [],
    this.pinnedAt,
    this.pinnedCommentId,
  });

  final String id;
  final String authorId;
  final String? communityId;
  final String content;

  /// Première photo, ou miniature de la vidéo.
  final String? imagePath;
  final DateTime createdAt;
  final PostVisibility visibility;
  final List<String> likedBy;
  final int commentCount;
  final int shareCount;
  final DateTime? editedAt;
  final String? videoPath;

  /// Carrousel (10 photos au plus).
  final List<String> images;
  final List<String> mentionIds;
  final DateTime? pinnedAt;

  /// Commentaire épinglé par l'auteur.
  final String? pinnedCommentId;

  int get likeCount => likedBy.length;

  bool get hasVideo => videoPath != null && videoPath!.isNotEmpty;

  /// Photos à afficher (carrousel, ou l'image seule des anciennes publications).
  List<String> get photos {
    if (images.isNotEmpty) return images;
    if (imagePath != null && !hasVideo) return [imagePath!];
    return const [];
  }

  bool isLikedBy(String userId) => likedBy.contains(userId);

  /// Ajoute ou retire le j'aime du membre (mise à jour optimiste).
  Post toggleLikeBy(String userId) => _withLikedBy(
        isLikedBy(userId) ? likedBy.where((id) => id != userId).toList() : [...likedBy, userId],
      );

  Post _withLikedBy(List<String> value) => Post(
        id: id,
        authorId: authorId,
        communityId: communityId,
        content: content,
        imagePath: imagePath,
        createdAt: createdAt,
        visibility: visibility,
        likedBy: value,
        commentCount: commentCount,
        shareCount: shareCount,
        editedAt: editedAt,
        videoPath: videoPath,
        images: images,
        mentionIds: mentionIds,
        pinnedAt: pinnedAt,
        pinnedCommentId: pinnedCommentId,
      );
}
