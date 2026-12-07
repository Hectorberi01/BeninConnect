import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class SetPostPinned {
  const SetPostPinned(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String postId, {required bool pinned}) => _repository.setPinned(postId, pinned: pinned);
}
