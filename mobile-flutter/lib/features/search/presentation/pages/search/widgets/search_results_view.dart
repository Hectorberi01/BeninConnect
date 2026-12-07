import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_state.dart';
import 'package:beninconnect/features/communities/presentation/controllers/membership_action_runner.dart';
import 'package:beninconnect/features/search/domain/entities/search_results.dart';
import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:beninconnect/shared/widgets/community_card.dart';
import 'package:beninconnect/shared/widgets/event_card.dart';
import 'package:beninconnect/shared/widgets/interactive_post_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:beninconnect/shared/widgets/user_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Résultats par section : membres, communautés, événements, publications.
class SearchResultsView extends ConsumerWidget {
  const SearchResultsView({
    super.key,
    required this.results,
    required this.communities,
    required this.communitiesState,
    required this.userId,
  });

  final SearchResults results;
  final List<Community> communities;
  final CommunitiesState communitiesState;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = results;
    final total = r.people.length + communities.length + r.events.length + r.posts.length;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 32),
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: MutedText(SearchRules.count(total))),
        if (r.people.isNotEmpty) ...[
          const SectionTitle(title: 'Membres'),
          for (final u in r.people)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: UserRow(key: ValueKey(u.id), user: u, onTap: () => context.push(AppRoutes.user(u.id))),
            ),
        ],
        if (communities.isNotEmpty) ...[
          const SectionTitle(title: 'Communautés'),
          for (final c in communities)
            CommunityCard(
              key: ValueKey(c.id),
              community: c,
              status: c.membershipOf(userId, communitiesState.pendingIds),
              busy: communitiesState.busyIds.contains(c.id),
              onTap: () => context.push(AppRoutes.community(c.id)),
              onMembershipPressed: () =>
                  MembershipActionRunner.run(context, ref, c, c.membershipOf(userId, communitiesState.pendingIds)),
            ),
        ],
        if (r.events.isNotEmpty) ...[
          const SectionTitle(title: 'Événements'),
          for (final e in r.events) EventCard(key: ValueKey(e.id), event: e),
        ],
        if (r.posts.isNotEmpty) ...[
          const SectionTitle(title: 'Publications'),
          for (final p in r.posts) InteractivePostCard(key: ValueKey(p.id), post: p, author: r.authors[p.authorId]),
        ],
      ],
    );
  }
}
