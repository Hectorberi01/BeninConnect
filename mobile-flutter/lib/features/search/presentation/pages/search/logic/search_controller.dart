import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/search/di/search_providers.dart';
import 'package:beninconnect/features/search/domain/entities/search_results.dart';
import 'package:beninconnect/features/search/domain/entities/search_scope.dart';
import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:beninconnect/features/search/presentation/pages/search/logic/search_state.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchControllerProvider = NotifierProvider.autoDispose<GlobalSearchController, SearchState>(GlobalSearchController.new);

/// Recherche globale : texte différé de 300 ms, portée, publications tenues à jour (j'aime, suppression).
class GlobalSearchController extends Notifier<SearchState> {
  Timer? _debounce;

  @override
  SearchState build() {
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(() {
      _debounce?.cancel();
      events.cancel();
    });
    return const SearchState();
  }

  void setText(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _run(text.trim(), state.scope));
  }

  void setScope(SearchScope scope) => _run(state.query, scope);

  Future<void> retry() => _run(state.query, state.scope);

  Future<void> _run(String query, SearchScope scope) async {
    if (!SearchRules.ready(query)) {
      state = SearchState(query: query, scope: scope);
      return;
    }
    state = state.copyWith(query: query, scope: scope, status: LoadStatus.loading);
    try {
      final results = await ref.read(searchEverythingProvider)(query, scope);
      if (ref.mounted && state.query == query && state.scope == scope) {
        state = state.copyWith(status: LoadStatus.ready, results: results);
      }
    } catch (error) {
      if (ref.mounted && state.query == query && state.scope == scope) {
        state = state.copyWith(status: LoadStatus.failure, results: const SearchResults(), errorMessage: AppException.messageOf(error));
      }
    }
  }

  void _onPostEvent(PostEvent event) =>
      state = state.copyWith(results: state.results.withPosts(PostListPatcher.apply(state.results.posts, event)));
}
