import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetSavedPosts {
  const GetSavedPosts(this._repository);

  final PostsRepository _repository;

  Future<List<Post>> call() => _repository.getSavedPosts();
}
