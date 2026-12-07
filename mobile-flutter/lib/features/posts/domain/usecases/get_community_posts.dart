import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetCommunityPosts {
  const GetCommunityPosts(this._repository);

  final PostsRepository _repository;

  Future<List<Post>> call(String communityId) => _repository.getCommunityPosts(communityId);
}
