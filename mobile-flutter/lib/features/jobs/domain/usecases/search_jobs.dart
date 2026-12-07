import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class SearchJobs {
  const SearchJobs(this._r);

  final JobsRepository _r;

  Future<JobPage> call(JobFilter filter, {String? cursor}) => _r.search(filter, cursor: cursor);
}
