import 'package:beninconnect/features/search/domain/entities/search_results.dart';
import 'package:beninconnect/features/search/domain/entities/search_scope.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Recherche en cours : texte retenu, portée, résultats.
class SearchState {
  const SearchState({
    this.query = '',
    this.scope = SearchScope.all,
    this.status = LoadStatus.ready,
    this.results = const SearchResults(),
    this.errorMessage,
  });

  /// Texte retenu après le délai de frappe.
  final String query;
  final SearchScope scope;
  final LoadStatus status;
  final SearchResults results;
  final String? errorMessage;

  SearchState copyWith({
    String? query,
    SearchScope? scope,
    LoadStatus? status,
    SearchResults? results,
    String? errorMessage,
  }) =>
      SearchState(
        query: query ?? this.query,
        scope: scope ?? this.scope,
        status: status ?? this.status,
        results: results ?? this.results,
        errorMessage: errorMessage,
      );
}
