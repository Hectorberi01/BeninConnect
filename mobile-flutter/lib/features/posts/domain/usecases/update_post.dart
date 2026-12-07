import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class UpdatePost {
  const UpdatePost(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String postId, PostDraft draft) => _repository.updatePost(postId, draft);
}
