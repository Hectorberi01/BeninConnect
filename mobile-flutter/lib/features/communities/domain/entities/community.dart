import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';

/// Communauté de la diaspora (ville, thème, association…).
class Community {
  const Community({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.country,
    required this.city,
    required this.visibility,
    required this.coverImage,
    required this.ownerId,
    required this.moderatorIds,
    required this.createdAt,
    required this.memberIds,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String country;
  final String city;
  final CommunityVisibility visibility;
  final String? coverImage;
  final String ownerId;
  final List<String> moderatorIds;
  final DateTime createdAt;
  final List<String> memberIds;

  bool get isPrivate => visibility == CommunityVisibility.private;

  int get memberCount => memberIds.length;

  /// « Lyon, France », ou « International » sans lieu.
  String get location {
    final place = [city, country].where((s) => s.isNotEmpty).join(', ');
    return place.isEmpty ? 'International' : place;
  }

  /// Statut du membre ; pendingIds : communautés où il a une demande en attente.
  MembershipStatus membershipOf(String userId, Set<String> pendingIds) {
    if (ownerId == userId) return MembershipStatus.owner;
    if (memberIds.contains(userId)) return MembershipStatus.member;
    return pendingIds.contains(id) ? MembershipStatus.pending : MembershipStatus.none;
  }

  /// Contenu masqué aux non-membres d'une communauté privée.
  bool isRestrictedFor(String userId) =>
      isPrivate && ownerId != userId && !memberIds.contains(userId);
}
