import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class PinComment {
  const PinComment(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String postId, String? commentId) => _repository.pinComment(postId, commentId);
}
