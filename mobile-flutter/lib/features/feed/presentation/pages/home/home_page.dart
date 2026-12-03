import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/logic/home_feed_controller.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_feed_sliver.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_header.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Accueil : en-tête et fil d'actualité.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _loadMoreThreshold = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final state = ref.watch(homeFeedControllerProvider);
    final controller = ref.read(homeFeedControllerProvider.notifier);

    Future<void> refresh() async {
      final error = await controller.refresh();
      if (error != null) AppToast.show(error, kind: ToastKind.error);
    }

    Future<void> like(Post post) async {
      final error = await controller.toggleLike(post);
      if (error != null) AppToast.show(error, kind: ToastKind.error);
    }

    return Scaffold(
      body: ScreenBackground(
        child: RefreshIndicator(
          onRefresh: refresh,
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < _loadMoreThreshold) controller.loadMore();
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: HomeHeader(
                    user: user,
                    onProfileTap: () => context.go(AppRoutes.profile),
                    onSearchTap: AppToast.comingSoon,
                    onNotificationsTap: AppToast.comingSoon,
                  ),
                ),
                const SliverToBoxAdapter(child: SectionTitle(title: "Fil d'actualité")),
                HomeFeedSliver(
                  state: state,
                  currentUserId: user.id,
                  onLike: like,
                  onRetry: refresh,
                  onDiscoverCommunities: () => context.go(AppRoutes.communities),
                  onUnavailableAction: AppToast.comingSoon,
                  onCommunityTap: (id) => context.push(AppRoutes.community(id)),
                ),
                SliverToBoxAdapter(child: SizedBox(height: LayoutMetrics.tabBarSpace(context))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
