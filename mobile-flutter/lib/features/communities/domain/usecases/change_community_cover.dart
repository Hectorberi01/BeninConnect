import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

/// Créateur et modérateurs seulement.
class ChangeCommunityCover {
  const ChangeCommunityCover(this._repository);

  final CommunitiesRepository _repository;

  Future<Community> call(String communityId, String coverPath) => _repository.changeCover(communityId, coverPath);
}
