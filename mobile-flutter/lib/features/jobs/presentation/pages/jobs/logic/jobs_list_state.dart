import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Offres chargées page par page pour les filtres choisis.
class JobsListState {
  const JobsListState({
    this.status = LoadStatus.loading,
    this.filter = const JobFilter(),
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final LoadStatus status;
  final JobFilter filter;
  final List<JobOfferSummary> items;

  /// Null : dernière page atteinte.
  final String? nextCursor;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasMore => nextCursor != null;

  JobsListState copyWith({
    LoadStatus? status,
    JobFilter? filter,
    List<JobOfferSummary>? items,
    String? Function()? nextCursor,
    bool? isLoadingMore,
    String? errorMessage,
  }) =>
      JobsListState(
        status: status ?? this.status,
        filter: filter ?? this.filter,
        items: items ?? this.items,
        nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}
