import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/feed/domain/repositories/feed_repository.dart';

/// Publications visibles d'une communauté, des plus récentes aux plus anciennes.
class GetCommunityPosts {
  const GetCommunityPosts(this._repository);

  final FeedRepository _repository;

  Future<List<Post>> call(String communityId) => _repository.getCommunityPosts(communityId);
}
