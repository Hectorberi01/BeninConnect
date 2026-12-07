import 'package:beninconnect/shared/models/reaction.dart';

/// Commentaire d'une publication ; les réponses n'ont qu'un niveau.
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.content,
    required this.createdAt,
    required this.reactions,
    this.parentId,
    this.mentionIds = const [],
  });

  final String id;
  final String postId;
  final String authorId;
  final String content;
  final DateTime createdAt;
  final List<Reaction> reactions;
  final String? parentId;
  final List<String> mentionIds;

  bool get isReply => parentId != null;

  Comment withReactions(List<Reaction> value) => Comment(
        id: id,
        postId: postId,
        authorId: authorId,
        content: content,
        createdAt: createdAt,
        reactions: value,
        parentId: parentId,
        mentionIds: mentionIds,
      );
}
