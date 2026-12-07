import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_providers.dart';
import 'package:beninconnect/features/banners/presentation/controllers/home_banners_provider.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/logic/home_feed_controller.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/explore_chips.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_hero.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_enabled_provider.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_feed_sliver.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_header.dart';
// OFFRES D'EMPLOI MASQUÉES DE L'ACCUEIL (04/12/2026) : décommenter pour les remettre.
// import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_latest_jobs.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_upcoming_events.dart';
// import 'package:beninconnect/features/jobs/presentation/controllers/job_providers.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Accueil : en-tête, bannières du tableau de bord, raccourcis, événements, fil d'actualité.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _loadMoreThreshold = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final state = ref.watch(homeFeedControllerProvider);
    final controller = ref.read(homeFeedControllerProvider.notifier);
    final voyages = ref.watch(voyagesEnabledProvider).value ?? false;
    final banners = ref.watch(homeBannersProvider).value ?? const [];

    Future<void> refresh() async {
      ref
        ..invalidate(homeBannersProvider)
        ..invalidate(upcomingEventsProvider);
      // ref.invalidate(latestJobsProvider);
      final error = await controller.refresh();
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
                    onSearchTap: () => context.push(AppRoutes.search),
                    onNotificationsTap: () => context.push(AppRoutes.notifications),
                    unreadNotifications: ref.watch(unreadNotificationsControllerProvider),
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeHero(banners: banners, voyagesEnabled: voyages),
                ),
                SliverToBoxAdapter(child: ExploreChips(voyagesEnabled: voyages)),
                const SliverToBoxAdapter(child: HomeUpcomingEvents()),
                // OFFRES D'EMPLOI MASQUÉES : accessibles par le raccourci Emplois.
                // const SliverToBoxAdapter(child: HomeLatestJobs()),
                const SliverToBoxAdapter(child: SectionTitle(title: "Fil d'actualité")),
                HomeFeedSliver(
                  state: state,
                  onRetry: refresh,
                  onDiscoverCommunities: () => context.go(AppRoutes.communities),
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
