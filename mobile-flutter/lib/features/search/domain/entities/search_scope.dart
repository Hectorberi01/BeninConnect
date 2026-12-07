/// Portée de la recherche.
enum SearchScope {
  all('Tout'),
  people('Membres'),
  posts('Publications'),
  communities('Communautés'),
  events('Événements');

  const SearchScope(this.label);

  final String label;

  /// Vrai si cette portée inclut target.
  bool includes(SearchScope target) => this == all || this == target;
}
