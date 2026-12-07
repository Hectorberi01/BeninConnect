import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Prestataires chargés page par page pour les critères choisis.
class ServiceSearchState {
  const ServiceSearchState({
    required this.filter,
    this.status = LoadStatus.loading,
    this.items = const [],
    this.total = 0,
    this.nextCursor,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final ServiceSearchFilter filter;
  final LoadStatus status;
  final List<ProviderCard> items;
  final int total;
  final String? nextCursor;
  final bool isLoadingMore;
  final String? errorMessage;

  ServiceSearchState copyWith({
    ServiceSearchFilter? filter,
    LoadStatus? status,
    List<ProviderCard>? items,
    int? total,
    String? Function()? nextCursor,
    bool? isLoadingMore,
    String? errorMessage,
  }) =>
      ServiceSearchState(
        filter: filter ?? this.filter,
        status: status ?? this.status,
        items: items ?? this.items,
        total: total ?? this.total,
        nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}
