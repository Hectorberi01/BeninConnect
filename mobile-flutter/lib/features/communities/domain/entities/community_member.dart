import 'package:beninconnect/features/communities/domain/entities/community_role.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Membre d'une communauté et son rôle.
class CommunityMember {
  const CommunityMember({required this.user, required this.role});

  final User user;
  final CommunityRole role;
}
