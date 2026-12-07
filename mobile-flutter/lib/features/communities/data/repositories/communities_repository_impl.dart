import 'package:beninconnect/features/communities/data/datasources/communities_remote_data_source.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/domain/entities/new_community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class CommunitiesRepositoryImpl implements CommunitiesRepository {
  CommunitiesRepositoryImpl(this._remote);

  final CommunitiesRemoteDataSource _remote;

  @override
  Future<List<Community>> getCommunities() => _remote.getAll();

  @override
  Future<Community> getCommunity(String id) => _remote.getById(id);

  @override
  Future<List<Community>> getCommunitiesByIds(Iterable<String> ids) async {
    final unique = ids.toSet().toList();
    return unique.isEmpty ? const [] : _remote.getBatch(unique);
  }

  @override
  Future<List<Community>> getMemberCommunities(String userId) => _remote.getMemberCommunities(userId);

  @override
  Future<Community> createCommunity(NewCommunity community) => _remote.create(community);

  @override
  Future<Community> changeCover(String communityId, String coverPath) => _remote.changeCover(communityId, coverPath);

  @override
  Future<List<String>> getCategories() => _remote.getCategories();

  @override
  Future<List<CommunityMember>> getMembers(String communityId) => _remote.getMembers(communityId);

  @override
  Future<Set<String>> getMyJoinRequests() async => (await _remote.getMyJoinRequests()).toSet();

  @override
  Future<MembershipStatus> join(String communityId) => _remote.join(communityId);

  @override
  Future<MembershipStatus> leave(String communityId) => _remote.leave(communityId);

  @override
  Future<MembershipStatus> cancelJoinRequest(String communityId) =>
      _remote.cancelJoinRequest(communityId);
}
