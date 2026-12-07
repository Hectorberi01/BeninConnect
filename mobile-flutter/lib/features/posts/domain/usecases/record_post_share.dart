import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class RecordPostShare {
  const RecordPostShare(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String postId) => _repository.recordShare(postId);
}
