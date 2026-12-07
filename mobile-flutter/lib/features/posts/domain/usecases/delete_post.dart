
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class DeletePost {
  const DeletePost(this._repository);

  final PostsRepository _repository;

  Future<void> call(String postId) => _repository.delete(postId);
}
