import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetPost {
  const GetPost(this._repository);

  final PostsRepository _repository;

  Future<Post> call(String id) => _repository.getPost(id);
}
