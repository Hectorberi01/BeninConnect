import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetCommunities {
  const GetCommunities(this._repository);

  final CommunitiesRepository _repository;

  Future<List<Community>> call() => _repository.getCommunities();
}
