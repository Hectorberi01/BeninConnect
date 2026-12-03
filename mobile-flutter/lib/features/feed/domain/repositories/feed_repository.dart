import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';

abstract interface class FeedRepository {
  Future<Paged<Post>> getFeed({required int skip, required int take});

  Future<List<Post>> getCommunityPosts(String communityId);

  /// Renvoie la publication à jour.
  Future<Post> toggleLike(String postId);
}
