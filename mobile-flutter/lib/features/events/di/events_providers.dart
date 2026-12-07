import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/events/data/datasources/events_remote_data_source.dart';
import 'package:beninconnect/features/events/data/repositories/events_repository_impl.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';
import 'package:beninconnect/features/events/domain/usecases/create_event.dart';
import 'package:beninconnect/features/events/domain/usecases/get_community_events.dart';
import 'package:beninconnect/features/events/domain/usecases/get_event.dart';
import 'package:beninconnect/features/events/domain/usecases/get_event_categories.dart';
import 'package:beninconnect/features/events/domain/usecases/get_event_cities.dart';
import 'package:beninconnect/features/events/domain/usecases/get_events.dart';
import 'package:beninconnect/features/events/domain/usecases/toggle_participation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => EventsRepositoryImpl(EventsRemoteDataSource(ref.watch(apiClientProvider))),
);

EventsRepository _repo(Ref ref) => ref.watch(eventsRepositoryProvider);

final getEventsProvider = Provider((ref) => GetEvents(_repo(ref)));
final getEventProvider = Provider((ref) => GetEvent(_repo(ref)));
final getCommunityEventsProvider = Provider((ref) => GetCommunityEvents(_repo(ref)));
final getEventCategoriesProvider = Provider((ref) => GetEventCategories(_repo(ref)));
final getEventCitiesProvider = Provider((ref) => GetEventCities(_repo(ref)));
final createEventProvider = Provider((ref) => CreateEvent(_repo(ref)));
final toggleParticipationProvider = Provider((ref) => ToggleParticipation(_repo(ref)));
