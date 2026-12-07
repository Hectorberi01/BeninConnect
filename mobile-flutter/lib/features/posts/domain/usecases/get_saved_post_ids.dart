
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class GetSavedPostIds {
  const GetSavedPostIds(this._repository);

  final PostsRepository _repository;

  Future<Set<String>> call() => _repository.getSavedPostIds();
}
