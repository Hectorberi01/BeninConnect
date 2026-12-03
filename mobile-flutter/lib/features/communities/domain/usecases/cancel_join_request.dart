import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class CancelJoinRequest {
  const CancelJoinRequest(this._repository);

  final CommunitiesRepository _repository;

  Future<MembershipStatus> call(String communityId) => _repository.cancelJoinRequest(communityId);
}
