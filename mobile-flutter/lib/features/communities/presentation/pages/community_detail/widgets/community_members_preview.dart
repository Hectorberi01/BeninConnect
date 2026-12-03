import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/user_row.dart';
import 'package:flutter/material.dart';

/// Premiers membres et accès à la liste complète.
class CommunityMembersPreview extends StatelessWidget {
  const CommunityMembersPreview({
    super.key,
    required this.members,
    required this.onMemberTap,
    required this.onSeeAll,
  });

  static const previewCount = 8;

  final List<CommunityMember> members;
  final ValueChanged<CommunityMember> onMemberTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final member in members.take(previewCount))
          UserRow(
            user: member.user,
            subtitle: member.user.location,
            badge: member.role.badgeLabel,
            onTap: () => onMemberTap(member),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(label: 'Voir tous les membres', kind: AppButtonKind.ghost, onPressed: onSeeAll),
        ),
      ],
    );
  }
}
