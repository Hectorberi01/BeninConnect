import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class ReactToComment {
  const ReactToComment(this._repository);

  final PostsRepository _repository;

  Future<Comment> call(String postId, String commentId, String emoji) => _repository.reactToComment(postId, commentId, emoji);
}
