import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/communities/data/datasources/communities_remote_data_source.dart';
import 'package:beninconnect/features/communities/data/repositories/communities_repository_impl.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';
import 'package:beninconnect/features/communities/domain/usecases/cancel_join_request.dart';
import 'package:beninconnect/features/communities/domain/usecases/change_community_cover.dart';
import 'package:beninconnect/features/communities/domain/usecases/create_community.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_communities.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_communities_by_ids.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_community.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_community_categories.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_community_members.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_member_communities.dart';
import 'package:beninconnect/features/communities/domain/usecases/get_my_join_requests.dart';
import 'package:beninconnect/features/communities/domain/usecases/join_community.dart';
import 'package:beninconnect/features/communities/domain/usecases/leave_community.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final communitiesRemoteDataSourceProvider = Provider<CommunitiesRemoteDataSource>(
  (ref) => CommunitiesRemoteDataSource(ref.watch(apiClientProvider)),
);

final communitiesRepositoryProvider = Provider<CommunitiesRepository>(
  (ref) => CommunitiesRepositoryImpl(ref.watch(communitiesRemoteDataSourceProvider)),
);

final getCommunitiesProvider = Provider((ref) => GetCommunities(ref.watch(communitiesRepositoryProvider)));
final getCommunityProvider = Provider((ref) => GetCommunity(ref.watch(communitiesRepositoryProvider)));
final getCommunitiesByIdsProvider =
    Provider((ref) => GetCommunitiesByIds(ref.watch(communitiesRepositoryProvider)));
final getCommunityCategoriesProvider =
    Provider((ref) => GetCommunityCategories(ref.watch(communitiesRepositoryProvider)));
final getCommunityMembersProvider =
    Provider((ref) => GetCommunityMembers(ref.watch(communitiesRepositoryProvider)));
final getMyJoinRequestsProvider =
    Provider((ref) => GetMyJoinRequests(ref.watch(communitiesRepositoryProvider)));
final joinCommunityProvider = Provider((ref) => JoinCommunity(ref.watch(communitiesRepositoryProvider)));
final leaveCommunityProvider = Provider((ref) => LeaveCommunity(ref.watch(communitiesRepositoryProvider)));
final cancelJoinRequestProvider =
    Provider((ref) => CancelJoinRequest(ref.watch(communitiesRepositoryProvider)));
final getMemberCommunitiesProvider =
    Provider((ref) => GetMemberCommunities(ref.watch(communitiesRepositoryProvider)));
final createCommunityProvider = Provider((ref) => CreateCommunity(ref.watch(communitiesRepositoryProvider)));
final changeCommunityCoverProvider =
    Provider((ref) => ChangeCommunityCover(ref.watch(communitiesRepositoryProvider)));
