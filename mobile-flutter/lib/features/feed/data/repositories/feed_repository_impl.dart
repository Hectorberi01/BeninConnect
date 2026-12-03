import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/feed/domain/repositories/feed_repository.dart';

class FeedRepositoryImpl implements FeedRepository {
  FeedRepositoryImpl(this._remote);

  final FeedRemoteDataSource _remote;

  @override
  Future<Paged<Post>> getFeed({required int skip, required int take}) =>
      _remote.getFeed(skip, take);

  @override
  Future<List<Post>> getCommunityPosts(String communityId) =>
      _remote.getPosts(communityId: communityId);

  @override
  Future<Post> toggleLike(String postId) => _remote.toggleLike(postId);
}
