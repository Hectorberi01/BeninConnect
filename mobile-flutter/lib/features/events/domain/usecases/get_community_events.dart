import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class GetCommunityEvents {
  const GetCommunityEvents(this._r);

  final EventsRepository _r;

  Future<List<CommunityEvent>> call(String communityId) => _r.getCommunityEvents(communityId);
}
