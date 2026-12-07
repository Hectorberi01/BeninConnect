import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_search_filter.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_place_rules.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages/logic/trip_search_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tripSearchControllerProvider =
    NotifierProvider.autoDispose<TripSearchController, TripSearchState>(TripSearchController.new);

/// Recherche de départs : lieux saisis (différés de 350 ms), date limite, type de colis ; pages de 20.
class TripSearchController extends Notifier<TripSearchState> {
  Timer? _debounce;

  @override
  TripSearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(load);
    return const TripSearchState();
  }

  /// Première page ; renvoie un message si le rechargement échoue alors que la liste est affichée.
  Future<String?> load() async {
    final filter = state.filter;
    try {
      final page = await ref.read(searchTripsProvider)(filter);
      if (ref.mounted && identical(state.filter, filter)) {
        state = state.copyWith(status: LoadStatus.ready, items: page.items, total: page.total, nextCursor: () => page.nextCursor);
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

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.isLoadingMore || state.status != LoadStatus.ready) return;
    final filter = state.filter;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref.read(searchTripsProvider)(filter, cursor: cursor);
      if (!ref.mounted || !identical(state.filter, filter)) return;
      final seen = {for (final t in state.items) t.id};
      state = state.copyWith(
        items: [...state.items, for (final t in page.items) if (seen.add(t.id)) t],
        nextCursor: () => page.nextCursor,
        isLoadingMore: false,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isLoadingMore: false);
    }
  }

  /// Lieux saisis (ville et pays de départ et d'arrivée).
  void setPlaces({required String fromCity, required String fromCountry, required String toCity, required String toCountry}) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _apply(
        state.filter.copyWith(
          from: () => TripPlaceRules.of(fromCity, fromCountry),
          to: () => TripPlaceRules.of(toCity, toCountry),
        ),
      );
    });
  }

  void setBefore(DateTime? day) => _apply(state.filter.copyWith(before: () => day));

  void setCategory(ParcelCategory? category) => _apply(state.filter.copyWith(category: () => category));

  /// Alerte sur l'itinéraire recherché (les deux pays sont nécessaires).
  Future<ActionOutcome?> createAlert() async {
    final f = state.filter;
    if (!f.canCreateAlert || state.creatingAlert) return null;
    state = state.copyWith(creatingAlert: true);
    try {
      await ref.read(createRouteAlertProvider)(RouteAlertInput(from: f.from!, to: f.to!, before: f.before));
      ref.invalidate(routeAlertsProvider);
      return const ActionOutcome.success('Alerte créée : vous serez prévenu dès qu’un trajet correspond.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    } finally {
      if (ref.mounted) state = state.copyWith(creatingAlert: false);
    }
  }

  void _apply(TripSearchFilter filter) {
    state = state.copyWith(filter: filter, status: LoadStatus.loading, items: const [], nextCursor: () => null);
    load();
  }
}
