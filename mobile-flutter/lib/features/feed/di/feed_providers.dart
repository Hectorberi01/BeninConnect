import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:beninconnect/features/feed/data/repositories/feed_repository_impl.dart';
import 'package:beninconnect/features/feed/domain/repositories/feed_repository.dart';
import 'package:beninconnect/features/feed/domain/usecases/get_community_posts.dart';
import 'package:beninconnect/features/feed/domain/usecases/get_feed_page.dart';
import 'package:beninconnect/features/feed/domain/usecases/toggle_post_like.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final feedRemoteDataSourceProvider = Provider<FeedRemoteDataSource>(
  (ref) => FeedRemoteDataSource(ref.watch(apiClientProvider)),
);

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepositoryImpl(ref.watch(feedRemoteDataSourceProvider)),
);

final getFeedPageProvider = Provider((ref) => GetFeedPage(ref.watch(feedRepositoryProvider)));

final togglePostLikeProvider =
    Provider((ref) => TogglePostLike(ref.watch(feedRepositoryProvider)));

final getCommunityPostsProvider =
    Provider((ref) => GetCommunityPosts(ref.watch(feedRepositoryProvider)));
