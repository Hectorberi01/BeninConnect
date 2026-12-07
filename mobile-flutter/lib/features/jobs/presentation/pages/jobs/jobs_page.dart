import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_providers.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/logic/jobs_list_controller.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/widgets/job_filters_row.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/job_card.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Offres d'emploi des sources partenaires : recherche, filtres, pagination.
class JobsPage extends ConsumerStatefulWidget {
  const JobsPage({super.key});

  @override
  ConsumerState<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends ConsumerState<JobsPage> {
  static const _loadMoreThreshold = 400.0;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    ref.read(jobsListControllerProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobsListControllerProvider);
    final controller = ref.read(jobsListControllerProvider.notifier);
    final facets = ref.watch(jobFacetsProvider).value ?? const JobFacets();

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Emploi',
              subtitle: 'Offres de France Travail, ReliefWeb…',
              actions: [
                IconButton(
                  tooltip: 'Mes offres favorites',
                  icon: Icon(Icons.bookmarks_outlined, color: context.colors.primary),
                  onPressed: () => context.push(AppRoutes.jobFavorites),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SearchField(controller: _search, placeholder: 'Métier, entreprise…', onChanged: controller.setQuery),
            ),
            JobFiltersRow(
              facets: facets,
              filter: state.filter,
              onCountry: controller.setCountry,
              onContract: controller.setContract,
              onRemote: controller.toggleRemote,
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(label: 'Chargement des offres…'),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                  ),
                LoadStatus.ready => RefreshIndicator(
                    onRefresh: () async {
                      final error = await controller.load();
                      if (error != null) AppToast.show(error, kind: ToastKind.error);
                    },
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (n.metrics.extentAfter < _loadMoreThreshold) controller.loadMore();
                        return false;
                      },
                      child: ListView.builder(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
                        itemCount: state.items.isEmpty ? 1 : state.items.length + 1,
                        itemBuilder: (context, index) {
                          if (state.items.isEmpty) {
                            return EmptyStateView(
                              icon: Icons.work_off_outlined,
                              title: 'Aucune offre trouvée',
                              message: 'Modifiez votre recherche ou vos filtres.',
                              actionLabel: state.filter.isEmpty ? null : 'Effacer les filtres',
                              onAction: state.filter.isEmpty ? null : _clear,
                            );
                          }
                          if (index < state.items.length) {
                            final job = state.items[index];
                            return JobCard(key: ValueKey(job.id), job: job);
                          }
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: state.isLoadingMore
                                  ? const CircularProgressIndicator()
                                  : state.hasMore
                                      ? const SizedBox.shrink()
                                      : const MutedText(
                                          'La candidature se fait sur le site de la source de chaque offre.',
                                          textAlign: TextAlign.center,
                                        ),
                            ),
                          );
                        },
                      ),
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
