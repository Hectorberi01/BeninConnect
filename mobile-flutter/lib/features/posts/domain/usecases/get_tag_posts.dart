import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetTagPosts {
  const GetTagPosts(this._repository);

  final PostsRepository _repository;

  Future<List<Post>> call(String tag) => _repository.getTagPosts(tag);
}
