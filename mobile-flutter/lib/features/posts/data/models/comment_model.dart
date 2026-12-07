import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/shared/models/reaction.dart';

abstract final class CommentModel {
  static Comment fromJson(Map<String, Object?> json) => Comment(
        id: json['id'] as String,
        postId: json['postId'] as String? ?? '',
        authorId: json['authorId'] as String,
        content: json['content'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        reactions: (json['reactions'] as List<Object?>? ?? const [])
            .cast<Map<String, Object?>>()
            .map((r) => Reaction(userId: r['userId'] as String, emoji: r['emoji'] as String))
            .toList(),
        parentId: json['parentId'] as String?,
        mentionIds: (json['mentionIds'] as List<Object?>? ?? const []).whereType<String>().toList(),
      );
}
