import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/community_section.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/widgets/community_card.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';

/// Sections de communautés, ou état vide si le filtre ne donne rien.
class CommunitiesList extends StatelessWidget {
  const CommunitiesList({
    super.key,
    required this.sections,
    required this.statusOf,
    required this.isBusy,
    required this.onOpen,
    required this.onMembershipPressed,
    required this.onClearFilters,
    required this.bottomPadding,
  });

  final List<CommunitySection> sections;
  final MembershipStatus Function(Community) statusOf;
  final bool Function(Community) isBusy;
  final ValueChanged<Community> onOpen;
  final ValueChanged<Community> onMembershipPressed;
  final VoidCallback onClearFilters;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      for (final section in sections) ...[
        SectionTitle(title: section.title),
        for (final community in section.communities)
          CommunityCard(
            key: ValueKey(community.id),
            community: community,
            status: statusOf(community),
            busy: isBusy(community),
            onTap: () => onOpen(community),
            onMembershipPressed: () => onMembershipPressed(community),
          ),
      ],
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: bottomPadding),
      children: children.isNotEmpty
          ? children
          : [
              EmptyStateView(
                icon: Icons.person_search_outlined,
                title: 'Aucune communauté trouvée',
                message: 'Essayez un autre mot-clé ou une autre catégorie.',
                actionLabel: 'Effacer les filtres',
                onAction: onClearFilters,
              ),
            ],
    );
  }
}
