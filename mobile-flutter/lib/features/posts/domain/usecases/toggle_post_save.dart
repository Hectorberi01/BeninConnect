
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class TogglePostSave {
  const TogglePostSave(this._repository);

  final PostsRepository _repository;

  Future<bool> call(String postId) => _repository.toggleSave(postId);
}
