
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetCommunityCategories {
  const GetCommunityCategories(this._repository);

  final CommunitiesRepository _repository;

  Future<List<String>> call() => _repository.getCategories();
}
