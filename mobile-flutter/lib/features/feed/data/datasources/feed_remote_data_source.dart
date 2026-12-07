import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/feed/data/models/post_page_model.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';

/// Appels HTTP du fil d'accueil.
class FeedRemoteDataSource {
  FeedRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Paged<Post>> getFeed(int skip, int take) async => PostPageModel.fromJson(
        await _api.get('api/feed', query: {'skip': skip, 'take': take}) as Map<String, Object?>,
      );
}
