/// Membre affiché : prénom et initiale seulement (contact par la messagerie).
class VoyagePerson {
  const VoyagePerson({required this.id, required this.name, required this.avatarColor, this.avatarImage});

  final String id;
  final String name;

  /// « #RRGGBB ».
  final String avatarColor;
  final String? avatarImage;
}
