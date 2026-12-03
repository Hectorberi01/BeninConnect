import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Miniature de vidéo avec icône de lecture (lecteur à porter).
class PostVideoThumbnail extends StatelessWidget {
  const PostVideoThumbnail({super.key, required this.thumbnailPath});

  final String? thumbnailPath;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(path: thumbnailPath),
          const ColoredBox(color: Color(0x33000000)),
          const Center(child: Icon(Icons.play_circle, size: 64, color: Colors.white)),
        ],
      ),
    );
  }
}
