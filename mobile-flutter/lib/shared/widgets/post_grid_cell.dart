import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Case de la grille : première photo (ou début du texte) et icônes épingle, carrousel, vidéo.
class PostGridCell extends StatelessWidget {
  const PostGridCell({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final photos = post.photos;
    final cover = photos.firstOrNull ?? post.imagePath;
    final preview = post.content.length > 60 ? post.content.substring(0, 60) : post.content;
    return Semantics(
      button: true,
      label: 'Publication : $preview',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          color: colors.surfaceVariant,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (cover != null)
                AppImage(path: cover)
              else
                Container(
                  color: colors.primaryLight,
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    post.content,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, height: 16 / 12, color: colors.primaryDark),
                  ),
                ),
              Positioned(
                top: 6,
                right: 6,
                child: Row(
                  children: [
                    if (post.pinnedAt != null) const Icon(Icons.push_pin, size: 16, color: Colors.white),
                    if (post.hasVideo)
                      const Icon(Icons.play_arrow, size: 18, color: Colors.white)
                    else if (photos.length > 1)
                      const Icon(Icons.collections, size: 16, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
