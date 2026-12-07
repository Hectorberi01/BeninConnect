import 'package:beninconnect/features/voyages/domain/entities/voyage_report_target.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class ReportVoyage {
  const ReportVoyage(this._r);

  final VoyagesRepository _r;

  Future<void> call(VoyageReportTarget target, String id, String reason) => _r.report(target, id, reason);
}
