/// Lien du membre connecté avec une communauté.
enum MembershipStatus {
  none,
  pending,
  member,
  owner;

  /// Accès au contenu réservé aux membres.
  bool get hasAccess => this == member || this == owner;
}
