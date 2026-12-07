import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/jobs/di/jobs_providers.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/logic/job_list_merger.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/logic/jobs_list_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jobsListControllerProvider =
    NotifierProvider.autoDispose<JobsListController, JobsListState>(JobsListController.new);

/// Recherche (différée de 350 ms), pays, contrat, télétravail ; pages de 20 offres.
class JobsListController extends Notifier<JobsListState> {
  Timer? _debounce;

  @override
  JobsListState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(load);
    return const JobsListState();
  }

  /// Première page ; renvoie un message si le rechargement échoue alors que la liste est affichée.
  Future<String?> load() async {
    final filter = state.filter;
    try {
      final page = await ref.read(searchJobsProvider)(filter);
      if (ref.mounted && identical(state.filter, filter)) {
        state = state.copyWith(status: LoadStatus.ready, items: page.items, nextCursor: () => page.nextCursor);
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
      final page = await ref.read(searchJobsProvider)(filter, cursor: cursor);
      if (!ref.mounted || !identical(state.filter, filter)) return;
      state = state.copyWith(
        items: JobListMerger.append(state.items, page.items),
        nextCursor: () => page.nextCursor,
        isLoadingMore: false,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isLoadingMore: false);
    }
  }

  void setQuery(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final value = text.trim();
      _apply(state.filter.copyWith(query: () => value.isEmpty ? null : value));
    });
  }

  void setCountry(String? country) => _apply(state.filter.copyWith(country: () => country));

  void setContract(JobContract? contract) => _apply(state.filter.copyWith(contract: () => contract));

  void toggleRemote() => _apply(state.filter.copyWith(remoteOnly: !state.filter.remoteOnly));

  void clear() {
    _debounce?.cancel();
    _apply(const JobFilter());
  }

  void _apply(JobFilter filter) {
    state = state.copyWith(filter: filter, status: LoadStatus.loading, items: const [], nextCursor: () => null);
    load();
  }
}
