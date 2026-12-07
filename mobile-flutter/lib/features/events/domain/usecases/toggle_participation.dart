import 'package:beninconnect/features/events/domain/entities/participation_result.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class ToggleParticipation {
  const ToggleParticipation(this._r);

  final EventsRepository _r;

  Future<ParticipationResult> call(String eventId) => _r.toggleParticipation(eventId);
}
