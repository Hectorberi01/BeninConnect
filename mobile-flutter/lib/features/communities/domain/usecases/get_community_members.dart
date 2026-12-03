import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetCommunityMembers {
  const GetCommunityMembers(this._repository);

  final CommunitiesRepository _repository;

  Future<List<CommunityMember>> call(String communityId) => _repository.getMembers(communityId);
}
