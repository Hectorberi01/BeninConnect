import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class GetFavoriteJobs {
  const GetFavoriteJobs(this._r);

  final JobsRepository _r;

  Future<List<JobOfferSummary>> call() => _r.getFavorites();
}
