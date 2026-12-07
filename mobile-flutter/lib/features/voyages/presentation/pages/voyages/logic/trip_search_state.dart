import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_search_filter.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Trajets chargés page par page pour les critères choisis.
class TripSearchState {
  const TripSearchState({
    this.filter = const TripSearchFilter(),
    this.status = LoadStatus.loading,
    this.items = const [],
    this.total = 0,
    this.nextCursor,
    this.isLoadingMore = false,
    this.creatingAlert = false,
    this.errorMessage,
  });

  final TripSearchFilter filter;
  final LoadStatus status;
  final List<TripCard> items;
  final int total;
  final String? nextCursor;
  final bool isLoadingMore;
  final bool creatingAlert;
  final String? errorMessage;

  TripSearchState copyWith({
    TripSearchFilter? filter,
    LoadStatus? status,
    List<TripCard>? items,
    int? total,
    String? Function()? nextCursor,
    bool? isLoadingMore,
    bool? creatingAlert,
    String? errorMessage,
  }) =>
      TripSearchState(
        filter: filter ?? this.filter,
        status: status ?? this.status,
        items: items ?? this.items,
        total: total ?? this.total,
        nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        creatingAlert: creatingAlert ?? this.creatingAlert,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}
