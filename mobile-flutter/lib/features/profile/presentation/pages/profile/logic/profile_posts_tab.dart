/// Onglets des publications du profil ; « Enregistrés » pour soi seulement.
enum ProfilePostsTab {
  grid('Grille'),
  list('Fil'),
  saved('Enregistrés');

  const ProfilePostsTab(this.label);

  final String label;

  static List<ProfilePostsTab> available({required bool isMe}) => isMe ? values : const [grid, list];
}
