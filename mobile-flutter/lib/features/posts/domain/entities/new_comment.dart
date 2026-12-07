/// Commentaire à publier.
class NewComment {
  const NewComment({required this.content, this.parentId, this.mentionIds = const []});

  final String content;

  /// Commentaire auquel on répond.
  final String? parentId;
  final List<String> mentionIds;
}
