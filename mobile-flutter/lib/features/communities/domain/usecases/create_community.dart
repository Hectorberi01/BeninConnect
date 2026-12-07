import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/new_community.dart';
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class CreateCommunity {
  const CreateCommunity(this._repository);

  final CommunitiesRepository _repository;

  Future<Community> call(NewCommunity community) => _repository.createCommunity(community);
}
