import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class GetEvent {
  const GetEvent(this._r);

  final EventsRepository _r;

  Future<CommunityEvent> call(String id) => _r.getEvent(id);
}
