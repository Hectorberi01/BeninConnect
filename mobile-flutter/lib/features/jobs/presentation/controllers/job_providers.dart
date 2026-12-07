import 'package:beninconnect/features/jobs/di/jobs_providers.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jobOfferProvider = FutureProvider.autoDispose.family<JobOffer, String>(
  (ref, id) => ref.watch(getJobOfferProvider)(id),
);

/// Pays et contrats proposés dans les filtres (gardés 5 minutes).
final jobFacetsProvider = FutureProvider.autoDispose<JobFacets>((ref) async {
  final facets = await ref.watch(getJobFacetsProvider)();
  final link = ref.keepAlive();
  Future<void>.delayed(const Duration(minutes: 5), link.close);
  return facets;
});

final favoriteJobsProvider = FutureProvider.autoDispose<List<JobOfferSummary>>(
  (ref) => ref.watch(getFavoriteJobsProvider)(),
);

/// Dernières offres (accueil).
final latestJobsProvider = FutureProvider.autoDispose<List<JobOfferSummary>>((ref) async {
  final page = await ref.watch(searchJobsProvider)(const JobFilter());
  return page.items.take(10).toList();
});
