import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class GetEvents {
  const GetEvents(this._r);

  final EventsRepository _r;

  Future<List<CommunityEvent>> call(EventFilter filter) => _r.getEvents(filter);
}
