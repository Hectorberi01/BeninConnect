import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/search/domain/entities/search_scope.dart';
import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:beninconnect/features/search/presentation/pages/search/logic/search_controller.dart';
import 'package:beninconnect/features/search/presentation/pages/search/widgets/search_results_view.dart';
import 'package:beninconnect/features/search/presentation/pages/search/widgets/search_suggestions.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/filter_chip_row.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Recherche globale : membres, publications (« #tag » compris), communautés, événements.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _suggest(String value) {
    _text.value = TextEditingValue(text: value, selection: TextSelection.collapsed(offset: value.length));
    ref.read(searchControllerProvider.notifier).setText(value);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final controller = ref.read(searchControllerProvider.notifier);
    final userId = ref.watch(currentUserProvider)?.id ?? '';
    final communitiesState = ref.watch(communitiesControllerProvider);
    final ready = SearchRules.ready(state.query);
    final communities = ready && state.scope.includes(SearchScope.communities)
        ? [for (final c in communitiesState.communities) if (SearchRules.communityMatches(c, state.query)) c]
        : const <Never>[];
    final r = state.results;
    final empty = r.people.isEmpty && r.posts.isEmpty && r.events.isEmpty && communities.isEmpty;

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Recherche'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchField(
                controller: _text,
                placeholder: 'Membres, publications, communautés…',
                onChanged: controller.setText,
              ),
            ),
            FilterChipRow<SearchScope>(
              options: [for (final s in SearchScope.values) FilterChipOption(value: s, label: s.label)],
              selected: state.scope,
              onSelected: (scope) => controller.setScope(scope ?? SearchScope.all),
            ),
            Expanded(
              child: !ready
                  ? SingleChildScrollView(child: SearchSuggestions(onSelected: _suggest))
                  : switch (state.status) {
                      LoadStatus.loading => const LoadingView(label: 'Recherche…'),
                      LoadStatus.failure => Center(
                          child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.retry),
                        ),
                      LoadStatus.ready when empty => Center(
                          child: EmptyStateView(
                            icon: Icons.search_off,
                            title: 'Aucun résultat',
                            message: 'Rien ne correspond à « ${state.query} ».',
                          ),
                        ),
                      LoadStatus.ready => SearchResultsView(
                          results: r,
                          communities: communities,
                          communitiesState: communitiesState,
                          userId: userId,
                        ),
                    },
            ),
          ],
        ),
      ),
    );
  }
}
