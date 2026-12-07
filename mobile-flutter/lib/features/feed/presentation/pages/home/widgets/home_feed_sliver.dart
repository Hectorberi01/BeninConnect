import 'package:beninconnect/features/feed/presentation/pages/home/logic/home_feed_state.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/feed_footer.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/interactive_post_card.dart';
import 'package:beninconnect/shared/widgets/post_skeleton.dart';
import 'package:flutter/material.dart';

/// Contenu du fil selon son état : squelettes, erreur, vide ou publications.
class HomeFeedSliver extends StatelessWidget {
  const HomeFeedSliver({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onDiscoverCommunities,
  });

  final HomeFeedState state;
  final VoidCallback onRetry;
  final VoidCallback onDiscoverCommunities;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      FeedStatus.loading => SliverList.list(children: const [PostSkeleton(), PostSkeleton()]),
      FeedStatus.failure => SliverToBoxAdapter(
          child: ErrorStateView(message: state.errorMessage ?? '', onRetry: onRetry),
        ),
      FeedStatus.ready when state.isEmpty => SliverToBoxAdapter(
          child: EmptyStateView(
            icon: Icons.newspaper,
            title: 'Votre fil est vide',
            message: 'Rejoignez des communautés ou publiez votre premier message.',
            actionLabel: 'Découvrir les communautés',
            onAction: onDiscoverCommunities,
          ),
        ),
      FeedStatus.ready => SliverList.builder(
          itemCount: state.posts.length + 1,
          itemBuilder: (_, index) {
            if (index == state.posts.length) {
              return FeedFooter(hasMore: state.hasMore, isLoadingMore: state.isLoadingMore);
            }
            final post = state.posts[index];
            return InteractivePostCard(
              key: ValueKey(post.id),
              post: post,
              author: state.authors[post.authorId],
              communityName: state.communities[post.communityId]?.name,
            );
          },
        ),
    };
  }
}
