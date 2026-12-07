import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/moderation/data/datasources/moderation_remote_data_source.dart';
import 'package:beninconnect/features/moderation/data/repositories/moderation_repository_impl.dart';
import 'package:beninconnect/features/moderation/domain/repositories/moderation_repository.dart';
import 'package:beninconnect/features/moderation/domain/usecases/block_member.dart';
import 'package:beninconnect/features/moderation/domain/usecases/get_blocked_members.dart';
import 'package:beninconnect/features/moderation/domain/usecases/unblock_member.dart';
import 'package:beninconnect/features/moderation/domain/usecases/report_content.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final moderationRepositoryProvider = Provider<ModerationRepository>(
  (ref) => ModerationRepositoryImpl(ModerationRemoteDataSource(ref.watch(apiClientProvider))),
);

final reportContentProvider = Provider((ref) => ReportContent(ref.watch(moderationRepositoryProvider)));
final blockMemberProvider = Provider((ref) => BlockMember(ref.watch(moderationRepositoryProvider)));
final unblockMemberProvider = Provider((ref) => UnblockMember(ref.watch(moderationRepositoryProvider)));
final getBlockedMembersProvider = Provider((ref) => GetBlockedMembers(ref.watch(moderationRepositoryProvider)));
