import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_state.dart';
import 'package:beninconnect/features/communities/presentation/controllers/membership_action.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final communitiesControllerProvider =
    NotifierProvider<CommunitiesController, CommunitiesState>(CommunitiesController.new);

/// Liste des communautés et adhésions (rejoindre, quitter, annuler une demande).
class CommunitiesController extends Notifier<CommunitiesState> {
  @override
  CommunitiesState build() {
    final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    if (userId != null) Future.microtask(refresh);
    return const CommunitiesState();
  }

  /// Renvoie un message si l'actualisation échoue alors qu'une liste est affichée.
  Future<String?> refresh() async {
    if (state.communities.isEmpty) state = const CommunitiesState();
    final getCommunities = ref.read(getCommunitiesProvider);
    final getPending = ref.read(getMyJoinRequestsProvider);
    final getCategories = ref.read(getCommunityCategoriesProvider);
    try {
      final communities = await getCommunities();
      final pending = await getPending();
      final categories = await _categoriesOrCurrent(getCategories.call);
      if (!ref.mounted) return null;
      state = CommunitiesState(
        status: LoadStatus.ready,
        communities: communities,
        pendingIds: pending,
        categories: categories,
      );
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.communities.isEmpty) {
        state = CommunitiesState(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  // Catégories facultatives : la liste s'affiche même sans elles.
  Future<List<String>> _categoriesOrCurrent(Future<List<String>> Function() load) async {
    try {
      return await load();
    } catch (_) {
      return state.categories;
    }
  }

  /// Nouvelle communauté (créée par le membre) en tête de liste.
  void addCreated(Community community) =>
      state = state.copyWith(communities: [community, ...state.communities.where((c) => c.id != community.id)]);

  /// Communauté modifiée ailleurs (couverture…).
  void replace(Community community) => state = state.copyWith(
        communities: [for (final c in state.communities) c.id == community.id ? community : c],
      );

  Future<ActionOutcome> changeMembership(Community community, MembershipAction action) async {
    if (state.busyIds.contains(community.id)) return const ActionOutcome.failure('Action en cours.');
    state = state.copyWith(busyIds: {...state.busyIds, community.id});
    try {
      final status = await switch (action) {
        MembershipAction.join => ref.read(joinCommunityProvider)(community.id),
        MembershipAction.leave => ref.read(leaveCommunityProvider)(community.id),
        MembershipAction.cancel => ref.read(cancelJoinRequestProvider)(community.id),
      };
      final updated = await ref.read(getCommunityProvider)(community.id);
      final pending = await ref.read(getMyJoinRequestsProvider)();
      if (ref.mounted) {
        state = state.copyWith(
          communities: [for (final c in state.communities) c.id == updated.id ? updated : c],
          pendingIds: pending,
          busyIds: state.busyIds.difference({community.id}),
        );
      }
      return ActionOutcome.success(_successMessage(community, action, status));
    } catch (error) {
      if (ref.mounted) state = state.copyWith(busyIds: state.busyIds.difference({community.id}));
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }

  String _successMessage(Community c, MembershipAction action, MembershipStatus status) =>
      switch (action) {
        MembershipAction.join => status == MembershipStatus.pending
            ? 'Demande envoyée aux administrateurs de la communauté.'
            : 'Vous avez rejoint « ${c.name} ».',
        MembershipAction.leave => 'Vous avez quitté « ${c.name} ».',
        MembershipAction.cancel => "Demande d'adhésion annulée.",
      };
}
