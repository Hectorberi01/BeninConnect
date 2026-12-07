import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';

abstract interface class JobsRepository {
  Future<JobPage> search(JobFilter filter, {String? cursor});

  Future<JobOffer> getOffer(String id);

  Future<JobFacets> getFacets();

  Future<List<JobOfferSummary>> getFavorites();

  Future<void> setFavorite(String id, {required bool favorite});

  /// Un signalement par membre et par offre.
  Future<void> report(String id, String reason);
}
