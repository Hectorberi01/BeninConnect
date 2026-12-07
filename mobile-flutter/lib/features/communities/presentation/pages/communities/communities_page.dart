import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/communities/presentation/controllers/membership_action_runner.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_filter_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_sections_builder.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/widgets/communities_list.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/filter_chip_row.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Onglet Communautés : recherche, catégories, mes communautés et recommandations.
class CommunitiesPage extends ConsumerStatefulWidget {
  const CommunitiesPage({super.key});

  @override
  ConsumerState<CommunitiesPage> createState() => _CommunitiesPageState();
}

class _CommunitiesPageState extends ConsumerState<CommunitiesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final error = await ref.read(communitiesControllerProvider.notifier).refresh();
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  void _clearFilters() {
    _search.clear();
    ref.read(communitiesFilterControllerProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final state = ref.watch(communitiesControllerProvider);
    final filter = ref.watch(communitiesFilterControllerProvider);
    final filterController = ref.read(communitiesFilterControllerProvider.notifier);

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Communautés',
              showBack: false,
              actions: [
                IconButton(
                  tooltip: 'Créer une communauté',
                  icon: Icon(Icons.add_circle_outline, color: context.colors.primary),
                  onPressed: () => context.push(AppRoutes.newCommunityPath),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SearchField(
                controller: _search,
                placeholder: 'Rechercher une communauté, une ville…',
                onChanged: filterController.setSearch,
              ),
            ),
            FilterChipRow<String>(
              options: [
                const FilterChipOption(value: null, label: 'Toutes'),
                for (final category in state.categories) FilterChipOption(value: category, label: category),
              ],
              selected: filter.category,
              onSelected: filterController.setCategory,
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(label: 'Chargement des communautés…'),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: _refresh),
                  ),
                LoadStatus.ready => RefreshIndicator(
                    onRefresh: _refresh,
                    child: CommunitiesList(
                      sections: CommunitiesSectionsBuilder.build(
                        communities: state.communities,
                        filter: filter,
                        userId: user.id,
                      ),
                      statusOf: (c) => c.membershipOf(user.id, state.pendingIds),
                      isBusy: (c) => state.busyIds.contains(c.id),
                      onOpen: (c) => context.push(AppRoutes.community(c.id)),
                      onMembershipPressed: (c) => MembershipActionRunner.run(
                        context,
                        ref,
                        c,
                        c.membershipOf(user.id, state.pendingIds),
                      ),
                      onClearFilters: _clearFilters,
                      bottomPadding: LayoutMetrics.tabBarSpace(context),
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
