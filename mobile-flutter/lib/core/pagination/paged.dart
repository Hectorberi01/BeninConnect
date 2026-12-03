/// Page de résultats renvoyée par l'API (skip / take).
class Paged<T> {
  const Paged({
    required this.items,
    required this.totalCount,
    required this.skip,
  });

  final List<T> items;
  final int totalCount;
  final int skip;

  bool get hasMore => skip + items.length < totalCount;
}
