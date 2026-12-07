import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class CreateEvent {
  const CreateEvent(this._r);

  final EventsRepository _r;

  Future<CommunityEvent> call(NewEvent event) => _r.create(event);
}
