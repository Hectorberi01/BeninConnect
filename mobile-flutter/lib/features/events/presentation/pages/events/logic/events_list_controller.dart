import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/entities/event_period.dart';
import 'package:beninconnect/features/events/presentation/pages/events/logic/events_list_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final eventsListControllerProvider =
    NotifierProvider.autoDispose<EventsListController, EventsListState>(EventsListController.new);

/// Recherche (différée de 300 ms), catégorie, ville et période.
class EventsListController extends Notifier<EventsListState> {
  Timer? _debounce;

  @override
  EventsListState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(load);
    return const EventsListState();
  }

  Future<String?> load() async {
    final filter = state.filter;
    try {
      final items = await ref.read(getEventsProvider)(filter);
      if (ref.mounted && identical(state.filter, filter)) {
        state = state.copyWith(status: LoadStatus.ready, items: items);
      }
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.status != LoadStatus.ready) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  void setSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final value = text.trim();
      _apply(state.filter.copyWith(search: () => value.isEmpty ? null : value));
    });
  }

  void setCategory(String? category) => _apply(state.filter.copyWith(category: () => category));

  void setCity(String? city) => _apply(state.filter.copyWith(city: () => city));

  void setPeriod(EventPeriod period) => _apply(state.filter.copyWith(period: period));

  void clear() {
    _debounce?.cancel();
    _apply(const EventFilter());
  }

  void _apply(EventFilter filter) {
    state = state.copyWith(filter: filter);
    load();
  }
}
