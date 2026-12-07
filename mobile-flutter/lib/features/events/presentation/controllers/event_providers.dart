import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_updates_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un événement, à jour de la dernière participation.
final eventProvider = FutureProvider.autoDispose.family<CommunityEvent, String>((ref, id) async {
  final event = await ref.watch(getEventProvider)(id);
  return ref.watch(eventUpdatesControllerProvider.select((u) => u[id])) ?? event;
});

final eventCategoriesProvider = FutureProvider.autoDispose<List<String>>((ref) => ref.watch(getEventCategoriesProvider)());

final eventCitiesProvider = FutureProvider.autoDispose<List<String>>((ref) => ref.watch(getEventCitiesProvider)());

/// Prochains événements (accueil).
final upcomingEventsProvider = FutureProvider.autoDispose<List<CommunityEvent>>((ref) async {
  final events = await ref.watch(getEventsProvider)(const EventFilter());
  return EventUpdatesController.apply(events.take(10).toList(), ref.watch(eventUpdatesControllerProvider));
});
