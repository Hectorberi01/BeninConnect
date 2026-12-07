import 'package:beninconnect/features/events/domain/entities/event_period.dart';

/// Filtres de la liste des événements ; null : pas de filtre.
class EventFilter {
  const EventFilter({this.search, this.category, this.city, this.period = EventPeriod.all});

  final String? search;
  final String? category;
  final String? city;
  final EventPeriod period;

  bool get isEmpty => (search ?? '').isEmpty && category == null && city == null && period == EventPeriod.all;

  EventFilter copyWith({
    String? Function()? search,
    String? Function()? category,
    String? Function()? city,
    EventPeriod? period,
  }) =>
      EventFilter(
        search: search == null ? this.search : search(),
        category: category == null ? this.category : category(),
        city: city == null ? this.city : city(),
        period: period ?? this.period,
      );
}
