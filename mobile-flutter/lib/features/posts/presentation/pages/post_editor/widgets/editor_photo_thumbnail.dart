import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_overlay_button.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Vignette d'une photo du carrousel ; la première sert de couverture.
class EditorPhotoThumbnail extends StatelessWidget {
  const EditorPhotoThumbnail({
    super.key,
    required this.path,
    required this.index,
    required this.isCover,
    required this.onRemove,
  });

  final String path;
  final int index;
  final bool isCover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 110,
        height: 110,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(path: path, semanticLabel: 'Photo ${index + 1}'),
            if (isCover)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(8)),
                  child: const Text('Couverture', style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: EditorOverlayButton(icon: Icons.close, label: 'Retirer la photo ${index + 1}', onTap: onRemove),
            ),
          ],
        ),
      ),
    );
  }
}
