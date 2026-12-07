import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Conversion JSON → Post (DTO de l'API).
abstract final class PostModel {
  static Post fromJson(Map<String, Object?> json) => Post(
        id: json['id'] as String,
        authorId: json['authorId'] as String,
        communityId: json['communityId'] as String?,
        content: json['content'] as String? ?? '',
        imagePath: json['imagePath'] as String?,
        createdAt: _date(json['createdAt']) ?? DateTime.now(),
        visibility: _visibility(json['visibility'] as String?),
        likedBy: _strings(json['likedBy']),
        commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
        shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
        editedAt: _date(json['editedAt']),
        videoPath: json['videoPath'] as String?,
        images: _strings(json['images']),
        mentionIds: _strings(json['mentionIds']),
        pinnedAt: _date(json['pinnedAt']),
        pinnedCommentId: json['pinnedCommentId'] as String?,
      );

  static String visibilityToJson(PostVisibility visibility) => switch (visibility) {
        PostVisibility.public => 'Public',
        PostVisibility.communityMembers => 'CommunityMembers',
        PostVisibility.onlyMe => 'OnlyMe',
      };

  static PostVisibility _visibility(String? value) => switch (value) {
        'CommunityMembers' => PostVisibility.communityMembers,
        'OnlyMe' => PostVisibility.onlyMe,
        _ => PostVisibility.public,
      };

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}

/// Liste de publications.
List<Post> postListFromJson(Object? json) =>
    (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(PostModel.fromJson).toList();
