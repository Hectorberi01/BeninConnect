import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/logic/community_members_state.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/user_row.dart';
import 'package:flutter/material.dart';

/// Membres filtrés, ou état vide.
class CommunityMembersList extends StatelessWidget {
  const CommunityMembersList({super.key, required this.members, required this.onMemberTap});

  final List<CommunityMember> members;
  final ValueChanged<CommunityMember> onMemberTap;

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const SingleChildScrollView(
        child: EmptyStateView(icon: Icons.person_search_outlined, title: 'Aucun membre trouvé'),
      );
    }
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
      itemCount: members.length,
      itemBuilder: (_, i) {
        final member = members[i];
        return UserRow(
          key: ValueKey(member.user.id),
          user: member.user,
          subtitle: CommunityMembersState.subtitleOf(member.user),
          badge: member.role.badgeLabel,
          onTap: () => onMemberTap(member),
        );
      },
    );
  }
}
