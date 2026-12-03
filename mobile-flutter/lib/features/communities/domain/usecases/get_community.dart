import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetCommunity {
  const GetCommunity(this._repository);

  final CommunitiesRepository _repository;

  Future<Community> call(String id) => _repository.getCommunity(id);
}
