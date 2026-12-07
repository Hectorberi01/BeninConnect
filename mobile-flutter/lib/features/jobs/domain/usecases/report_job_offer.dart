import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class ReportJobOffer {
  const ReportJobOffer(this._r);

  final JobsRepository _r;

  Future<void> call(String id, String reason) => _r.report(id, reason);
}
