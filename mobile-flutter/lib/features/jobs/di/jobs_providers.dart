import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/jobs/data/datasources/jobs_remote_data_source.dart';
import 'package:beninconnect/features/jobs/data/repositories/jobs_repository_impl.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';
import 'package:beninconnect/features/jobs/domain/usecases/get_favorite_jobs.dart';
import 'package:beninconnect/features/jobs/domain/usecases/get_job_facets.dart';
import 'package:beninconnect/features/jobs/domain/usecases/get_job_offer.dart';
import 'package:beninconnect/features/jobs/domain/usecases/report_job_offer.dart';
import 'package:beninconnect/features/jobs/domain/usecases/search_jobs.dart';
import 'package:beninconnect/features/jobs/domain/usecases/set_job_favorite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jobsRepositoryProvider = Provider<JobsRepository>(
  (ref) => JobsRepositoryImpl(JobsRemoteDataSource(ref.watch(apiClientProvider))),
);

JobsRepository _repo(Ref ref) => ref.watch(jobsRepositoryProvider);

final searchJobsProvider = Provider((ref) => SearchJobs(_repo(ref)));
final getJobOfferProvider = Provider((ref) => GetJobOffer(_repo(ref)));
final getJobFacetsProvider = Provider((ref) => GetJobFacets(_repo(ref)));
final getFavoriteJobsProvider = Provider((ref) => GetFavoriteJobs(_repo(ref)));
final setJobFavoriteProvider = Provider((ref) => SetJobFavorite(_repo(ref)));
final reportJobOfferProvider = Provider((ref) => ReportJobOffer(_repo(ref)));
