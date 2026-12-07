import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class GetJobOffer {
  const GetJobOffer(this._r);

  final JobsRepository _r;

  Future<JobOffer> call(String id) => _r.getOffer(id);
}
