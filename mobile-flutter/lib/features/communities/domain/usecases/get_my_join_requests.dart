
import 'package:beninconnect/features/communities/domain/repositories/communities_repository.dart';

class GetMyJoinRequests {
  const GetMyJoinRequests(this._repository);

  final CommunitiesRepository _repository;

  Future<Set<String>> call() => _repository.getMyJoinRequests();
}
