/// Recherche et catégorie choisies (category null = toutes).
class CommunitiesFilter {
  const CommunitiesFilter({this.search = '', this.category});

  final String search;
  final String? category;

  bool get isActive => search.trim().isNotEmpty || category != null;
}
