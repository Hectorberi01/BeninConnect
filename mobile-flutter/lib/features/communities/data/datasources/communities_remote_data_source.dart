import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/communities/data/models/community_member_model.dart';
import 'package:beninconnect/features/communities/data/models/community_model.dart';
import 'package:beninconnect/features/communities/data/models/membership_status_model.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/domain/entities/new_community.dart';

/// Appels HTTP de api/communities.
class CommunitiesRemoteDataSource {
  CommunitiesRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<Community>> getAll() async => CommunityModel.listFromJson(await _api.get('api/communities'));

  Future<Community> getById(String id) async =>
      CommunityModel.fromJson(await _api.get('api/communities/$id') as Map<String, Object?>);

  Future<List<Community>> getBatch(List<String> ids) async =>
      CommunityModel.listFromJson(await _api.post('api/communities/batch', body: {'ids': ids}));

  Future<List<Community>> getMemberCommunities(String userId) async =>
      CommunityModel.listFromJson(await _api.get('api/users/$userId/communities'));

  Future<Community> create(NewCommunity c) async => CommunityModel.fromJson(
        await _api.post('api/communities', body: {
          'name': c.name,
          'description': c.description,
          'category': c.category,
          'country': c.country,
          'city': c.city,
          'visibility': c.visibility == CommunityVisibility.private ? 'Private' : 'Public',
          'coverImage': c.coverImage,
        }) as Map<String, Object?>,
      );

  Future<Community> changeCover(String id, String coverPath) async => CommunityModel.fromJson(
        await _api.put('api/communities/$id/cover', body: {'coverImage': coverPath}) as Map<String, Object?>,
      );

  Future<List<String>> getCategories() async =>
      (await _api.get('api/communities/categories') as List<Object?>).whereType<String>().toList();

  Future<List<CommunityMember>> getMembers(String id) async =>
      (await _api.get('api/communities/$id/members') as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(CommunityMemberModel.fromJson)
          .toList();

  Future<List<String>> getMyJoinRequests() async =>
      (await _api.get('api/communities/join-requests/mine') as List<Object?>).whereType<String>().toList();

  Future<MembershipStatus> join(String id) async =>
      MembershipStatusModel.fromResponse(await _api.post('api/communities/$id/join'));

  Future<MembershipStatus> leave(String id) async =>
      MembershipStatusModel.fromResponse(await _api.delete('api/communities/$id/membership'));

  Future<MembershipStatus> cancelJoinRequest(String id) async =>
      MembershipStatusModel.fromResponse(await _api.delete('api/communities/$id/join-request'));
}
