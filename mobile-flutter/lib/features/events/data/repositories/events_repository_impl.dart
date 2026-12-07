import 'package:beninconnect/features/events/data/datasources/events_remote_data_source.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/entities/participation_result.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl(this._remote);

  final EventsRemoteDataSource _remote;

  @override
  Future<List<CommunityEvent>> getEvents(EventFilter filter) => _remote.list(filter);

  @override
  Future<CommunityEvent> getEvent(String id) => _remote.get(id);

  @override
  Future<List<CommunityEvent>> getCommunityEvents(String communityId) => _remote.ofCommunity(communityId);

  @override
  Future<List<String>> getCategories() => _remote.categories();

  @override
  Future<List<String>> getCities() => _remote.cities();

  @override
  Future<CommunityEvent> create(NewEvent event) => _remote.create(event);

  @override
  Future<ParticipationResult> toggleParticipation(String eventId) => _remote.toggle(eventId);
}
