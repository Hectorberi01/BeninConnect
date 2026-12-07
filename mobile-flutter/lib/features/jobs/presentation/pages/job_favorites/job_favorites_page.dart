import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_favorites_controller.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_providers.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/job_card.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Offres mises en favori (retirées de la liste dès qu'on les retire).
class JobFavoritesPage extends ConsumerWidget {
  const JobFavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteJobsProvider);
    final changes = ref.watch(jobFavoritesControllerProvider);
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Offres favorites'),
            Expanded(
              child: switch (favorites) {
                AsyncData(:final value) => () {
                    final jobs = [for (final j in value) if (JobFavoritesController.isFavorite(j, changes)) j];
                    return RefreshIndicator(
                      onRefresh: () => ref.refresh(favoriteJobsProvider.future),
                      child: ListView(
                        padding: EdgeInsets.only(top: 12, bottom: MediaQuery.paddingOf(context).bottom + 24),
                        children: [
                          if (jobs.isEmpty)
                            EmptyStateView(
                              icon: Icons.bookmark_border,
                              title: 'Aucune offre favorite',
                              message: 'Touchez le marque-page d’une offre pour la retrouver ici.',
                              actionLabel: 'Voir les offres',
                              onAction: () => context.pushReplacement(AppRoutes.jobs),
                            ),
                          for (final job in jobs) JobCard(key: ValueKey(job.id), job: job),
                        ],
                      ),
                    );
                  }(),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(favoriteJobsProvider),
                    ),
                  ),
                _ => const LoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
