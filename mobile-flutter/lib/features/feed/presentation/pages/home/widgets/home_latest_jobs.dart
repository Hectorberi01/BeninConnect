import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_providers.dart';
import 'package:beninconnect/shared/widgets/job_tile.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Dernières offres d'emploi en rangée horizontale (masquées s'il n'y en a pas).
class HomeLatestJobs extends ConsumerWidget {
  const HomeLatestJobs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(latestJobsProvider).value ?? const [];
    if (jobs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: "Offres d'emploi", actionLabel: 'Voir tout', onAction: () => context.push(AppRoutes.jobs)),
        SizedBox(
          height: 182,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [for (final job in jobs) JobTile(key: ValueKey(job.id), job: job)],
          ),
        ),
      ],
    );
  }
}
