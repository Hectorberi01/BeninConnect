import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_community_tile.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Communautés du membre, en rangée horizontale.
class ProfileCommunitiesRow extends StatelessWidget {
  const ProfileCommunitiesRow({super.key, required this.communities});

  final List<Community> communities;

  @override
  Widget build(BuildContext context) {
    if (communities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: MutedText('Aucune communauté pour le moment.'),
      );
    }
    return SizedBox(
      height: 136,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final community in communities)
            ProfileCommunityTile(
              community: community,
              onTap: () => context.push(AppRoutes.community(community.id)),
            ),
        ],
      ),
    );
  }
}
