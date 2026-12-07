/// Contenu signalable à la modération.
enum ReportTarget {
  post('Post', 'Signaler la publication'),
  comment('Comment', 'Signaler le commentaire'),
  user('User', 'Signaler ce membre'),
  community('Community', 'Signaler la communauté');

  const ReportTarget(this.apiValue, this.title);

  final String apiValue;
  final String title;
}
