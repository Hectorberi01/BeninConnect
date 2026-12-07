import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetMemberCommunities {
  const GetMemberCommunities(this._repository);

  final CommunitiesRepository _repository;

  Future<List<Community>> call(String userId) => _repository.getMemberCommunities(userId);
}
