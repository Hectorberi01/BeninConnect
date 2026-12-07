import 'package:beninconnect/features/moderation/domain/entities/report_reason.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

abstract interface class ModerationRepository {
  Future<void> report(ReportTarget target, String targetId, ReportReason reason);

  /// Plus de contenus ni de messages entre les deux membres.
  Future<void> blockMember(String userId);

  Future<void> unblockMember(String userId);

  Future<List<User>> getBlockedMembers();
}
