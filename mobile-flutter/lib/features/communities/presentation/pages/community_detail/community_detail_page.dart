import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/communities/presentation/controllers/community_share.dart';
import 'package:beninconnect/features/communities/presentation/controllers/membership_action_runner.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_detail_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_detail_state.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_cover_header.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_events_section.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_info_section.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_members_preview.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_posts_section.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_restricted_view.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/community_tab_bar.dart';
import 'package:beninconnect/features/media/presentation/controllers/capture_source_picker.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Page d'une communauté.
class CommunityDetailPage extends ConsumerWidget {
  const CommunityDetailPage({super.key, required this.communityId});

  final String communityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final provider = communityDetailControllerProvider(communityId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return Scaffold(
      body: ScreenBackground(
        child: switch (state.status) {
          LoadStatus.loading => const Column(
              children: [ScreenHeader(title: 'Communauté'), Expanded(child: LoadingView())],
            ),
          LoadStatus.failure => Column(
              children: [
                const ScreenHeader(title: 'Communauté'),
                Expanded(
                  child: Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                  ),
                ),
              ],
            ),
          LoadStatus.ready => _CommunityContent(
              state: state,
              community: state.community!,
              user: user,
              controller: controller,
            ),
        },
      ),
    );
  }
}

/// Contenu chargé (séparé pour lire l'état d'adhésion partagé).
class _CommunityContent extends ConsumerWidget {
  const _CommunityContent({
    required this.state,
    required this.community,
    required this.user,
    required this.controller,
  });

  final CommunityDetailState state;
  final Community community;
  final User user;
  final CommunityDetailController controller;

  Future<void> _reload() async {
    final error = await controller.load();
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingIds = ref.watch(communitiesControllerProvider.select((s) => s.pendingIds));
    final busy = ref.watch(communitiesControllerProvider.select((s) => s.busyIds.contains(community.id)));
    final status = community.membershipOf(user.id, pendingIds);

    final canManage = community.ownerId == user.id || community.moderatorIds.contains(user.id);

    Future<void> editCover() async {
      final source = await CaptureSourcePicker.show(context, title: 'Photo de couverture');
      if (source == null) return;
      final error = await controller.changeCover(source);
      if (error != null) AppToast.show(error, kind: ToastKind.error);
    }

    Future<void> onMembershipPressed() async {
      final changed = await MembershipActionRunner.run(context, ref, community, status);
      if (changed) await controller.load();
    }

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 32),
        children: [
          CommunityCoverHeader(
            coverImage: community.coverImage,
            onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.communities),
            onShare: () => CommunityShare.share(community),
            onReport: status == MembershipStatus.owner
                ? null
                : () => ModerationFlows.report(context, ref, ReportTarget.community, community.id),
            onCoverTap: () => context.push(
              AppRoutes.photos,
              extra: PhotoViewerArgs(paths: [?community.coverImage]),
            ),
            onEditCover: canManage ? editCover : null,
            isUploadingCover: state.isUploadingCover,
          ),
          CommunityInfoSection(
            community: community,
            status: status,
            busy: busy,
            onMembershipPressed: onMembershipPressed,
          ),
          if (community.isRestrictedFor(user.id))
            CommunityRestrictedView(requestPending: status == MembershipStatus.pending)
          else ...[
            CommunityTabBar(
              selected: state.tab,
              memberCount: community.memberCount,
              onSelected: controller.selectTab,
            ),
            const SizedBox(height: 16),
            switch (state.tab) {
              CommunityTab.posts => CommunityPostsSection(
                  posts: state.posts,
                  authors: state.authors,
                  canPublish: status.hasAccess,
                  onPublish: () => context.push(AppRoutes.newPost(communityId: community.id)),
                ),
              CommunityTab.members => CommunityMembersPreview(
                  members: state.members,
                  onMemberTap: (member) => context.push(AppRoutes.user(member.user.id)),
                  onSeeAll: () => context.push(AppRoutes.communityMembers(community.id)),
                ),
              CommunityTab.events => CommunityEventsSection(
                  events: state.events,
                  canCreate: status.hasAccess,
                  onCreate: () async {
                    await context.push(AppRoutes.newEvent(communityId: community.id));
                    await controller.load();
                  },
                ),
            },
          ],
        ],
      ),
    );
  }
}
