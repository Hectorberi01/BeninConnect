/// Affichage des publications d'un hashtag.
enum HashtagView {
  grid('Grille'),
  list('Fil');

  const HashtagView(this.label);

  final String label;
}
