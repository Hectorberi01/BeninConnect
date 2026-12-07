import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Liste des événements à venir pour les filtres choisis.
class EventsListState {
  const EventsListState({
    this.status = LoadStatus.loading,
    this.filter = const EventFilter(),
    this.items = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final EventFilter filter;
  final List<CommunityEvent> items;
  final String? errorMessage;

  /// « Aucun événement », « 1 événement à venir », « 3 événements à venir ».
  String get countLabel => switch (items.length) {
        0 => 'Aucun événement',
        1 => '1 événement à venir',
        final n => '$n événements à venir',
      };

  EventsListState copyWith({LoadStatus? status, EventFilter? filter, List<CommunityEvent>? items, String? errorMessage}) =>
      EventsListState(
        status: status ?? this.status,
        filter: filter ?? this.filter,
        items: items ?? this.items,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}
