import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final communitiesFilterControllerProvider =
    NotifierProvider.autoDispose<CommunitiesFilterController, CommunitiesFilter>(
  CommunitiesFilterController.new,
);

class CommunitiesFilterController extends Notifier<CommunitiesFilter> {
  @override
  CommunitiesFilter build() => const CommunitiesFilter();

  void setSearch(String value) =>
      state = CommunitiesFilter(search: value, category: state.category);

  void setCategory(String? value) =>
      state = CommunitiesFilter(search: state.search, category: value);

  void clear() => state = const CommunitiesFilter();
}
