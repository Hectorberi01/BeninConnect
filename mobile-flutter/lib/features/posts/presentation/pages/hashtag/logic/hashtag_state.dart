import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Publications d'un hashtag.
class HashtagState {
  const HashtagState({
    this.status = LoadStatus.loading,
    this.posts = const [],
    this.authors = const {},
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Post> posts;
  final Map<String, User> authors;
  final String? errorMessage;

  HashtagState copyWith({LoadStatus? status, List<Post>? posts, Map<String, User>? authors, String? errorMessage}) {
    return HashtagState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      authors: authors ?? this.authors,
      errorMessage: errorMessage,
    );
  }
}
