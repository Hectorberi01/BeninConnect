/// Rôle d'un membre dans une communauté.
enum CommunityRole {
  member,
  moderator,
  owner;

  /// Libellé du badge ; null pour un simple membre.
  String? get badgeLabel => switch (this) {
        CommunityRole.owner => 'Créateur',
        CommunityRole.moderator => 'Modérateur',
        CommunityRole.member => null,
      };
}
