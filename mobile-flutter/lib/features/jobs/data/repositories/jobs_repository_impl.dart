import 'package:beninconnect/features/jobs/data/datasources/jobs_remote_data_source.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class JobsRepositoryImpl implements JobsRepository {
  JobsRepositoryImpl(this._remote);

  final JobsRemoteDataSource _remote;

  @override
  Future<JobPage> search(JobFilter filter, {String? cursor}) => _remote.search(filter, cursor);

  @override
  Future<JobOffer> getOffer(String id) => _remote.get(id);

  @override
  Future<JobFacets> getFacets() => _remote.facets();

  @override
  Future<List<JobOfferSummary>> getFavorites() => _remote.favorites();

  @override
  Future<void> setFavorite(String id, {required bool favorite}) => _remote.setFavorite(id, favorite);

  @override
  Future<void> report(String id, String reason) => _remote.report(id, reason);
}
