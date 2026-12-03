import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/logic/community_members_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final communityMembersControllerProvider = NotifierProvider.autoDispose
    .family<CommunityMembersController, CommunityMembersState, String>(CommunityMembersController.new);

/// Liste complète des membres d'une communauté.
class CommunityMembersController extends Notifier<CommunityMembersState> {
  CommunityMembersController(this.communityId);

  final String communityId;

  @override
  CommunityMembersState build() {
    Future.microtask(load);
    return const CommunityMembersState();
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    final getCommunity = ref.read(getCommunityProvider);
    final getMembers = ref.read(getCommunityMembersProvider);
    state = state.copyWith(status: LoadStatus.loading);
    try {
      final community = await getCommunity(communityId);
      final members = await getMembers(communityId);
      if (!ref.mounted) return;
      state = state.copyWith(status: LoadStatus.ready, communityName: community.name, members: members);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: AppException.messageOf(error));
      }
    }
  }

  void setSearch(String value) => state = state.copyWith(search: value);
}
