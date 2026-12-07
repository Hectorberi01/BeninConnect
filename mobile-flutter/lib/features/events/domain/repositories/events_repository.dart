import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/entities/participation_result.dart';

abstract interface class EventsRepository {
  /// Événements à venir.
  Future<List<CommunityEvent>> getEvents(EventFilter filter);

  Future<CommunityEvent> getEvent(String id);

  Future<List<CommunityEvent>> getCommunityEvents(String communityId);

  Future<List<String>> getCategories();

  Future<List<String>> getCities();

  Future<CommunityEvent> create(NewEvent event);

  /// Inscrit ou désinscrit le membre connecté.
  Future<ParticipationResult> toggleParticipation(String eventId);
}
