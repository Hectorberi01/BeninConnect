import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/new_comment.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class AddComment {
  const AddComment(this._repository);

  final PostsRepository _repository;

  Future<Comment> call(String postId, NewComment comment) => _repository.addComment(postId, comment);
}
