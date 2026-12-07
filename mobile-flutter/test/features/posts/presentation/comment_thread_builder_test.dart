import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_row.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_thread_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../post_fixture.dart';

void main() {
  final comments = [
    commentFixture('c1', minute: 1),
    commentFixture('c2', minute: 2),
    commentFixture('r1', parentId: 'c1', minute: 3),
    commentFixture('r2', parentId: 'c1', minute: 4),
  ];

  List<String> ids(List<CommentRow> rows) => [
        for (final row in rows)
          switch (row) {
            CommentEntry(:final comment) => comment.id,
            RepliesToggle(:final rootId, :final expanded) => '${expanded ? '-' : '+'}$rootId',
          },
      ];

  test('réponses repliées : bouton « Voir » sous le commentaire', () {
    final rows = CommentThreadBuilder.build(comments: comments, pinnedCommentId: null, expanded: {});
    expect(ids(rows), ['c1', '+c1', 'c2']);
    expect((rows[1] as RepliesToggle).label, 'Voir les 2 autres réponses');
  });

  test('fil déplié : réponses dans l\'ordre, puis « Masquer »', () {
    final rows = CommentThreadBuilder.build(comments: comments, pinnedCommentId: null, expanded: {'c1'});
    expect(ids(rows), ['c1', 'r1', 'r2', '-c1', 'c2']);
  });

  test('commentaire épinglé en premier', () {
    final rows = CommentThreadBuilder.build(comments: comments, pinnedCommentId: 'c2', expanded: {});
    expect(ids(rows).first, 'c2');
    expect((rows.first as CommentEntry).isPinned, isTrue);
  });
}
