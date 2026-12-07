import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversation_launcher.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/member_options_flow.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_content.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_controller.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_sheet.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_state.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_about_section.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_actions_row.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_activities_card.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_voyage_block.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_avatar.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_communities_row.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_cover.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_header.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_identity_section.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_posts_section.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_stats_card.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Profil : onglet « Profil » (userId null) ou /user/:id.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, this.userId, this.showBack = false});

  final String? userId;
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final id = userId ?? me.id;
    final provider = profileControllerProvider(id);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    Widget withHeader(Widget child) => Column(
          children: [
            if (showBack) const ScreenHeader(title: 'Profil'),
            Expanded(child: child),
          ],
        );

    return Scaffold(
      body: ScreenBackground(
        child: switch (state.status) {
          LoadStatus.loading => withHeader(const LoadingView(label: 'Chargement du profil…')),
          LoadStatus.failure => withHeader(
              Center(child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load)),
            ),
          LoadStatus.ready => _ProfileView(
              // Mon profil suit la session (modifications immédiates).
              user: id == me.id ? me : state.user!,
              isMe: id == me.id,
              showBack: showBack,
              state: state,
              controller: controller,
            ),
        },
      ),
    );
  }
}

class _ProfileView extends ConsumerWidget {
  const _ProfileView({
    required this.user,
    required this.isMe,
    required this.showBack,
    required this.state,
    required this.controller,
  });

  final User user;
  final bool isMe;
  final bool showBack;
  final ProfileState state;
  final ProfileController controller;

  void _viewPhoto(BuildContext context, String? path) {
    if (path == null) return;
    context.push(AppRoutes.photos, extra: PhotoViewerArgs(paths: [path]));
  }

  Future<void> _changeImage(BuildContext context, ProfileImageKind kind) async {
    final current = kind == ProfileImageKind.avatar ? user.avatarImage : user.coverImage;
    final action = await ProfileImageSheet.show(context, kind, hasImage: current != null);
    if (action == null || !context.mounted) return;
    if (action == ProfileImageAction.view) return _viewPhoto(context, current);
    final outcome = await controller.changeImage(kind, action);
    if (outcome != null) {
      AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
    }
  }

  Future<void> _openOptions(BuildContext context, WidgetRef ref) async {
    final blocked = await MemberOptionsFlow.open(context, ref, user, isBlocked: state.isBlocked);
    if (blocked != null) controller.setBlocked(blocked);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Se déconnecter ?',
      message: 'Vous pourrez vous reconnecter avec votre adresse email et votre mot de passe.',
      confirmLabel: 'Se déconnecter',
      destructive: true,
    );
    if (confirmed) await ref.read(sessionControllerProvider.notifier).signOut();
  }

  Future<void> _reload() async {
    final error = await controller.load();
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ProfileContent.of(state.posts, state.communities, isMe: isMe);
    final coverHeight = 150 + MediaQuery.paddingOf(context).top;
    final changing = state.changingImage;

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: EdgeInsets.only(
          bottom: showBack ? MediaQuery.paddingOf(context).bottom + 32 : LayoutMetrics.tabBarSpace(context),
        ),
        children: [
          ProfileHeader(
            coverHeight: coverHeight,
            cover: ProfileCover(
              coverImage: user.coverImage,
              height: coverHeight,
              onCoverTap: () => _viewPhoto(context, user.coverImage),
              onBack: showBack ? () => context.canPop() ? context.pop() : context.go(AppRoutes.home) : null,
              onSettings: isMe ? () => context.push(AppRoutes.settings) : null,
              onOptions: isMe ? null : () => _openOptions(context, ref),
              onEditCover: isMe ? () => _changeImage(context, ProfileImageKind.cover) : null,
              isUploading: changing == ProfileImageKind.cover,
            ),
            avatar: ProfileAvatar(
              user: user,
              editable: isMe,
              isUploading: changing == ProfileImageKind.avatar,
              onTap: isMe
                  ? () => _changeImage(context, ProfileImageKind.avatar)
                  : user.avatarImage == null
                      ? null
                      : () => _viewPhoto(context, user.avatarImage),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileIdentitySection(user: user),
                ProfileStatsCard(
                  posts: content.posts.length,
                  communities: content.communities.length,
                  likes: content.likeCount,
                ),
                ProfileActionsRow(
                  isMe: isMe,
                  isOfficial: user.isOfficial,
                  onEdit: () => context.push(AppRoutes.profileEdit),
                  onMessage: () => user.isOfficial
                      ? ConversationLauncher.support(context, ref)
                      : ConversationLauncher.withMember(context, ref, user.id),
                  onQr: () => context.push(AppRoutes.userQr(user.id)),
                ),
              ],
            ),
          ),
          if (isMe) ...[const SectionTitle(title: 'Mes activités'), const ProfileActivitiesCard()],
          if (!user.isOfficial) ProfileVoyageBlock(userId: user.id, isMe: isMe),
          const SectionTitle(title: 'À propos'),
          ProfileAboutSection(user: user, isMe: isMe),
          const SectionTitle(title: 'Communautés'),
          ProfileCommunitiesRow(communities: content.communities),
          const SectionTitle(title: 'Publications'),
          ProfilePostsSection(
            user: user,
            isMe: isMe,
            tab: state.tab,
            posts: content.posts,
            recentPosts: content.recentPosts,
            savedPosts: state.savedPosts,
            communities: state.communities,
            onTabChanged: controller.selectTab,
          ),
          if (isMe)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: AppButton(
                label: 'Se déconnecter',
                icon: Icons.logout,
                kind: AppButtonKind.danger,
                onPressed: () => _signOut(context, ref),
              ),
            ),
        ],
      ),
    );
  }
}
