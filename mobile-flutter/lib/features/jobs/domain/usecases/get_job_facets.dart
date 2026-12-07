import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class GetJobFacets {
  const GetJobFacets(this._r);

  final JobsRepository _r;

  Future<JobFacets> call() => _r.getFacets();
}
