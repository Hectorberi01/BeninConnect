/// Tri de la recherche.
enum ServiceSort {
  relevance('Relevance', 'Pertinence'),
  distance('Distance', 'Distance'),
  rating('Rating', 'Note'),
  recent('Recent', 'Récents');

  const ServiceSort(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ServiceSort fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => relevance);
}
