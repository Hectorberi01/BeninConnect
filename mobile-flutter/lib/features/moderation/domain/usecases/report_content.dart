import 'package:beninconnect/features/moderation/domain/entities/report_reason.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';

class ReportContent {
  const ReportContent(this._repository);

  final ModerationRepository _repository;

  Future<void> call(ReportTarget target, String targetId, ReportReason reason) =>
      _repository.report(target, targetId, reason);
}
