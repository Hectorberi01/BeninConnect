import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class TogglePostLike {
  const TogglePostLike(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String postId) => _repository.toggleLike(postId);
}
