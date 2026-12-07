import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetComments {
  const GetComments(this._repository);

  final PostsRepository _repository;

  Future<List<Comment>> call(String postId) => _repository.getComments(postId);
}
