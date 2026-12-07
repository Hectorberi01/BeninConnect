import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

Post postFixture({
  String id = 'p1',
  String authorId = 'a1',
  String content = 'Bonjour',
  int shares = 0,
  PostVisibility visibility = PostVisibility.public,
  List<String> likedBy = const [],
}) =>
    Post(
      id: id,
      authorId: authorId,
      communityId: null,
      content: content,
      imagePath: null,
      createdAt: DateTime(2026),
      visibility: visibility,
      likedBy: likedBy,
      commentCount: 0,
      shareCount: shares,
    );

Comment commentFixture(String id, {String? parentId, int minute = 0}) => Comment(
      id: id,
      postId: 'p1',
      authorId: 'u1',
      content: 'Commentaire $id',
      createdAt: DateTime(2026, 1, 1, 10, minute),
      reactions: const [],
      parentId: parentId,
    );
