import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/domain/entities/new_community.dart';

abstract interface class CommunitiesRepository {
  Future<List<Community>> getCommunities();

  Future<Community> getCommunity(String id);

  Future<List<Community>> getCommunitiesByIds(Iterable<String> ids);

  Future<List<String>> getCategories();

  Future<Community> createCommunity(NewCommunity community);

  /// coverPath : Covers/… ou uploads/….
  Future<Community> changeCover(String communityId, String coverPath);

  /// Communautés dont le membre fait partie.
  Future<List<Community>> getMemberCommunities(String userId);

  Future<List<CommunityMember>> getMembers(String communityId);

  /// Communautés où le membre connecté a une demande en attente.
  Future<Set<String>> getMyJoinRequests();

  /// Membre (publique) ou demande en attente (privée).
  Future<MembershipStatus> join(String communityId);

  Future<MembershipStatus> leave(String communityId);

  Future<MembershipStatus> cancelJoinRequest(String communityId);
}
