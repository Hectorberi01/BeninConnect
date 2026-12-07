import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetAuthorPosts {
  const GetAuthorPosts(this._repository);

  final PostsRepository _repository;

  Future<List<Post>> call(String authorId) => _repository.getAuthorPosts(authorId);
}
