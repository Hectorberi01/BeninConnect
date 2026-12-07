import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class CreatePost {
  const CreatePost(this._repository);

  final PostsRepository _repository;

  Future<Post> call(PostDraft draft) => _repository.createPost(draft);
}
