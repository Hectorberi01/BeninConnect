import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/feed/domain/repositories/feed_repository.dart';

class GetFeedPage {
  const GetFeedPage(this._repository);

  final FeedRepository _repository;

  Future<Paged<Post>> call({required int skip, int take = AppConfig.feedPageSize}) =>
      _repository.getFeed(skip: skip, take: take);
}
