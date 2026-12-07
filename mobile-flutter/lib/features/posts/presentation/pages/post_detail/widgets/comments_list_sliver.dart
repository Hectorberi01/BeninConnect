import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_row.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/comment_tile.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/replies_toggle_row.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Commentaires et réponses, ou invitation à commenter.
class CommentsListSliver extends StatelessWidget {
  const CommentsListSliver({
    super.key,
    required this.rows,
    required this.users,
    required this.currentUserId,
    required this.postAuthorId,
    required this.onReply,
    required this.onReact,
    required this.onLongPress,
    required this.onMenu,
    required this.onToggleThread,
    required this.onAuthorTap,
  });

  final List<CommentRow> rows;
  final Map<String, User> users;
  final String currentUserId;
  final String postAuthorId;
  final ValueChanged<Comment> onReply;
  final void Function(Comment comment, String emoji) onReact;
  final ValueChanged<Comment> onLongPress;
  final void Function(Comment comment, User author, bool isPinned) onMenu;
  final ValueChanged<String> onToggleThread;
  final ValueChanged<String> onAuthorTap;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: MutedText('Soyez le premier à commenter.', style: TextStyle(fontSize: 15)),
        ),
      );
    }
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, i) => switch (rows[i]) {
        RepliesToggle(:final rootId, :final label) =>
          RepliesToggleRow(label: label, onTap: () => onToggleThread(rootId)),
        CommentEntry(:final comment, :final isPinned) => switch (users[comment.authorId]) {
            null => const SizedBox.shrink(),
            final author => CommentTile(
                key: ValueKey(comment.id),
                comment: comment,
                author: author,
                currentUserId: currentUserId,
                isPinned: isPinned,
                isByPostAuthor: comment.authorId == postAuthorId,
                showMenu: (postAuthorId == currentUserId && !comment.isReply) || comment.authorId != currentUserId,
                onReply: () => onReply(comment),
                onReact: (emoji) => onReact(comment, emoji),
                onLongPress: () => onLongPress(comment),
                onMenu: () => onMenu(comment, author, isPinned),
                onAuthorTap: () => onAuthorTap(comment.authorId),
              ),
          },
      },
    );
  }
}
