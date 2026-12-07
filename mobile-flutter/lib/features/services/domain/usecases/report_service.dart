import 'package:beninconnect/features/services/domain/entities/service_report_target.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class ReportService {
  const ReportService(this._r);

  final ServicesRepository _r;

  Future<void> call(ServiceReportTarget target, String id, String reason) => _r.report(target, id, reason);
}
