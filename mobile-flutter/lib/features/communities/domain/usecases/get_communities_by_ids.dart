import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

/// Communautés demandées, indexées par id.
class GetCommunitiesByIds {
  const GetCommunitiesByIds(this._repository);

  final CommunitiesRepository _repository;

  Future<Map<String, Community>> call(Iterable<String> ids) async {
    final communities = await _repository.getCommunitiesByIds(ids);
    return {for (final c in communities) c.id: c};
  }
}
