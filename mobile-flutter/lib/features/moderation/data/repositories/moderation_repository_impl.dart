import 'package:beninconnect/features/moderation/data/datasources/moderation_remote_data_source.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_reason.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class ModerationRepositoryImpl implements ModerationRepository {
  ModerationRepositoryImpl(this._remote);

  final ModerationRemoteDataSource _remote;

  @override
  Future<void> report(ReportTarget target, String targetId, ReportReason reason) =>
      _remote.report(target.apiValue, targetId, reason.apiValue);

  @override
  Future<void> blockMember(String userId) => _remote.block(userId);

  @override
  Future<void> unblockMember(String userId) => _remote.unblock(userId);

  @override
  Future<List<User>> getBlockedMembers() => _remote.getBlocked();
}
