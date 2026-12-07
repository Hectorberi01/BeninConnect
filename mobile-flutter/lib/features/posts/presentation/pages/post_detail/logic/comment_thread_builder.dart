import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_row.dart';

/// Commentaires d'origine (épinglé d'abord, puis du plus ancien au plus récent),
/// suivis de leurs réponses quand le fil est déplié.
abstract final class CommentThreadBuilder {
  static List<CommentRow> build({
    required List<Comment> comments,
    required String? pinnedCommentId,
    required Set<String> expanded,
  }) {
    final roots = comments.where((c) => !c.isReply).toList()
      ..sort((a, b) {
        final pinned = (b.id == pinnedCommentId ? 1 : 0) - (a.id == pinnedCommentId ? 1 : 0);
        return pinned != 0 ? pinned : a.createdAt.compareTo(b.createdAt);
      });
    final rows = <CommentRow>[];
    for (final root in roots) {
      final replies = comments.where((c) => c.parentId == root.id).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final open = expanded.contains(root.id);
      rows.add(CommentEntry(comment: root, isPinned: root.id == pinnedCommentId));
      if (open) rows.addAll(replies.map((r) => CommentEntry(comment: r, isPinned: false)));
      if (replies.isNotEmpty) rows.add(RepliesToggle(rootId: root.id, count: replies.length, expanded: open));
    }
    return rows;
  }
}
