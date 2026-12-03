import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/feed/domain/repositories/feed_repository.dart';

class TogglePostLike {
  const TogglePostLike(this._repository);

  final FeedRepository _repository;

  Future<Post> call(String postId) => _repository.toggleLike(postId);
}
