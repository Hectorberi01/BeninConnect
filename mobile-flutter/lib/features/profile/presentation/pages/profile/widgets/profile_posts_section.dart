import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_posts_tab.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/interactive_post_card.dart';
import 'package:beninconnect/shared/widgets/post_grid.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Publications du membre : grille, fil des plus récentes ou enregistrements.
class ProfilePostsSection extends StatelessWidget {
  const ProfilePostsSection({
    super.key,
    required this.user,
    required this.isMe,
    required this.tab,
    required this.posts,
    required this.recentPosts,
    required this.savedPosts,
    required this.communities,
    required this.onTabChanged,
  });

  final User user;
  final bool isMe;
  final ProfilePostsTab tab;
  final List<Post> posts;
  final List<Post> recentPosts;

  /// Null : en cours de chargement.
  final List<Post>? savedPosts;

  /// Pour afficher le nom de la communauté sur les cartes.
  final List<Community> communities;
  final ValueChanged<ProfilePostsTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SegmentedControl<ProfilePostsTab>(
            value: tab,
            onChanged: onTabChanged,
            options: [
              for (final t in ProfilePostsTab.available(isMe: isMe)) SelectOption(value: t, label: t.label),
            ],
          ),
        ),
        _content(context),
      ],
    );
  }

  Widget _content(BuildContext context) {
    if (tab == ProfilePostsTab.saved) {
      final saved = savedPosts;
      if (saved == null) {
        return const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator());
      }
      if (saved.isEmpty) {
        return const EmptyStateView(
          icon: Icons.bookmark_border,
          title: 'Aucune publication enregistrée',
          message: 'Touchez le signet sous une publication pour la retrouver ici. '
              'Vous seul voyez vos enregistrements.',
        );
      }
      return PostGrid(posts: saved);
    }
    if (posts.isEmpty) {
      return EmptyStateView(
        icon: Icons.article_outlined,
        title: 'Aucune publication',
        message: isMe ? 'Partagez votre première publication avec la communauté.' : null,
        actionLabel: isMe ? 'Publier' : null,
        onAction: isMe ? () => context.push(AppRoutes.newPostPath) : null,
      );
    }
    if (tab == ProfilePostsTab.grid) return PostGrid(posts: posts);
    final names = {for (final c in communities) c.id: c.name};
    return Column(
      children: [
        for (final post in recentPosts)
          InteractivePostCard(
            key: ValueKey(post.id),
            post: post,
            author: user,
            communityName: names[post.communityId],
          ),
      ],
    );
  }
}
