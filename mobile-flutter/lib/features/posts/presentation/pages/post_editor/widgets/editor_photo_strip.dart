import 'package:beninconnect/features/posts/domain/entities/post_rules.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_photo_thumbnail.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Photos choisies (défilement horizontal) et compteur.
class EditorPhotoStrip extends StatelessWidget {
  const EditorPhotoStrip({super.key, required this.photos, required this.onRemove});

  final List<EditorPhoto> photos;
  final ValueChanged<EditorPhoto> onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => EditorPhotoThumbnail(
                key: ValueKey(photos[i].displayPath),
                path: photos[i].displayPath,
                index: i,
                isCover: i == 0 && photos.length > 1,
                onRemove: () => onRemove(photos[i]),
              ),
            ),
          ),
          const SizedBox(height: 6),
          MutedText('${photos.length} / ${PostRules.maxPhotos} photos'),
        ],
      ),
    );
  }
}
