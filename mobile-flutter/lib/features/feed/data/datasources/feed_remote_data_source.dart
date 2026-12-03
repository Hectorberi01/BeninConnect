import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/feed/data/models/post_model.dart';
import 'package:beninconnect/features/feed/data/models/post_page_model.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';

/// Appels HTTP du fil et des publications.
class FeedRemoteDataSource {
  FeedRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Paged<Post>> getFeed(int skip, int take) async => PostPageModel.fromJson(
        await _api.get('api/feed', query: {'skip': skip, 'take': take}) as Map<String, Object?>,
      );

  Future<List<Post>> getPosts({String? communityId}) async =>
      (await _api.get('api/posts', query: {'communityId': ?communityId}) as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(PostModel.fromJson)
          .toList();

  Future<Post> toggleLike(String postId) async =>
      PostModel.fromJson(await _api.post('api/posts/$postId/like') as Map<String, Object?>);
}
