import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/logic/home_feed_state.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/feed_footer.dart';
import 'package:beninconnect/shared/widgets/post_card.dart';
import 'package:beninconnect/shared/widgets/post_skeleton.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:flutter/material.dart';

/// Contenu du fil selon son état : squelettes, erreur, vide ou publications.
class HomeFeedSliver extends StatelessWidget {
  const HomeFeedSliver({
    super.key,
    required this.state,
    required this.currentUserId,
    required this.onLike,
    required this.onRetry,
    required this.onDiscoverCommunities,
    required this.onUnavailableAction,
    required this.onCommunityTap,
  });

  final HomeFeedState state;
  final String currentUserId;
  final ValueChanged<Post> onLike;
  final VoidCallback onRetry;
  final VoidCallback onDiscoverCommunities;
  final VoidCallback onUnavailableAction;
  final ValueChanged<String> onCommunityTap;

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
            final communityId = post.communityId;
            return PostCard(
              key: ValueKey(post.id),
              post: post,
              author: state.authors[post.authorId],
              currentUserId: currentUserId,
              onLike: () => onLike(post),
              onUnavailableAction: onUnavailableAction,
              communityName: communityId == null ? null : state.communities[communityId]?.name,
              onCommunityTap: communityId == null ? null : () => onCommunityTap(communityId),
            );
          },
        ),
    };
  }
}
