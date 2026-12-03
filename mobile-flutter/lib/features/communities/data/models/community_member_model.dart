import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/domain/entities/community_role.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';

abstract final class CommunityMemberModel {
  static CommunityMember fromJson(Map<String, Object?> json) => CommunityMember(
        user: UserModel.fromJson(json['user'] as Map<String, Object?>),
        role: switch (json['role']) {
          'Owner' => CommunityRole.owner,
          'Moderator' => CommunityRole.moderator,
          _ => CommunityRole.member,
        },
      );
}
