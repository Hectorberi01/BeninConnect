import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

enum FeedStatus { loading, ready, failure }

/// État du fil d'accueil.
class HomeFeedState {
  const HomeFeedState({
    this.status = FeedStatus.loading,
    this.posts = const [],
    this.authors = const {},
    this.communities = const {},
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final FeedStatus status;
  final List<Post> posts;

  /// Auteurs résolus en lot, par id.
  final Map<String, User> authors;

  /// Communautés des publications, par id.
  final Map<String, Community> communities;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get isEmpty => status == FeedStatus.ready && posts.isEmpty;

  HomeFeedState copyWith({
    FeedStatus? status,
    List<Post>? posts,
    Map<String, User>? authors,
    Map<String, Community>? communities,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return HomeFeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      authors: authors ?? this.authors,
      communities: communities ?? this.communities,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }
}
