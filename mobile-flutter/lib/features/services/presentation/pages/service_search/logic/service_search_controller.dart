import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/entities/service_sort.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/provider_list_merger.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/service_search_args.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/service_search_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final serviceSearchControllerProvider = NotifierProvider.autoDispose
    .family<ServiceSearchController, ServiceSearchState, ServiceSearchArgs>(ServiceSearchController.new);

/// Recherche de prestataires : texte et ville différés de 350 ms, autres filtres immédiats.
class ServiceSearchController extends Notifier<ServiceSearchState> {
  ServiceSearchController(this.args);

  final ServiceSearchArgs args;
  Timer? _debounce;

  @override
  ServiceSearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(load);
    return ServiceSearchState(
      filter: ServiceSearchFilter(
        categoryId: args.categoryId,
        query: args.query,
        city: Places.matchCity(args.city, country: args.country),
      ),
    );
  }

  /// Première page ; renvoie un message si le rechargement échoue alors que la liste est affichée.
  Future<String?> load() async {
    final filter = state.filter;
    try {
      final page = await ref.read(searchProvidersProvider)(filter);
      if (ref.mounted && identical(state.filter, filter)) {
        state = state.copyWith(
          status: LoadStatus.ready,
          items: page.items,
          total: page.total,
          nextCursor: () => page.nextCursor,
        );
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
      final page = await ref.read(searchProvidersProvider)(filter, cursor: cursor);
      if (!ref.mounted || !identical(state.filter, filter)) return;
      state = state.copyWith(
        items: ProviderListMerger.append(state.items, page.items),
        nextCursor: () => page.nextCursor,
        isLoadingMore: false,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isLoadingMore: false);
    }
  }

  void setQuery(String text) => _later(() {
        final value = text.trim();
        return state.filter.copyWith(query: () => value.isEmpty ? null : value);
      });

  /// Ville saisie : seule une ville de la liste est retenue.
  void setCityText(String text) => _later(() {
        final city = Places.matchCity(text);
        if (identical(city, state.filter.city)) return null;
        return state.filter.copyWith(city: () => city);
      });

  void setCategory(String? id) => _apply(state.filter.copyWith(categoryId: () => id));

  void setRadius(int km) => _apply(state.filter.copyWith(radiusKm: km));

  void toggleAtHome() => _apply(state.filter.copyWith(atHome: !state.filter.atHome));

  void toggleVerified() => _apply(state.filter.copyWith(verifiedOnly: !state.filter.verifiedOnly));

  void toggleMinRating() => _apply(state.filter.copyWith(minRating4: !state.filter.minRating4));

  void setPriceMax(int? max) => _apply(state.filter.copyWith(priceMax: () => max));

  void setSort(ServiceSort sort) => _apply(state.filter.copyWith(sort: sort));

  /// next renvoie null : rien n'a changé.
  void _later(ServiceSearchFilter? Function() next) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (next() case final filter?) _apply(filter);
    });
  }

  void _apply(ServiceSearchFilter filter) {
    state = state.copyWith(filter: filter, status: LoadStatus.loading, items: const [], nextCursor: () => null);
    load();
  }
}
