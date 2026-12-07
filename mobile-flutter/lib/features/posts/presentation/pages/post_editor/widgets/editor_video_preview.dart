import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_overlay_button.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Miniature de la vidéo choisie, durée et bouton pour la retirer.
class EditorVideoPreview extends StatelessWidget {
  const EditorVideoPreview({super.key, required this.video, required this.onRemove});

  final EditorVideo video;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final durationMs = video is DeviceVideo ? (video as DeviceVideo).video.durationMs : 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (video.thumbnailPath != null) AppImage(path: video.thumbnailPath),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(15)),
                    child: Row(
                      children: [
                        const Icon(Icons.play_arrow, size: 18, color: Colors.white),
                        if (durationMs > 0) ...[
                          const SizedBox(width: 4),
                          Text(DateFormatter.duration(durationMs), style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: EditorOverlayButton(icon: Icons.close, label: 'Retirer la vidéo', onTap: onRemove),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
