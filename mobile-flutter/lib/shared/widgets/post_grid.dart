import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/shared/widgets/post_grid_cell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Grille de publications en 3 colonnes (à placer dans une liste qui défile).
class PostGrid extends StatelessWidget {
  const PostGrid({super.key, required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 1),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return PostGridCell(post: post, onTap: () => context.push(AppRoutes.post(post.id)));
      },
    );
  }
}
