import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/shared/widgets/like_burst.dart';
import 'package:beninconnect/shared/widgets/post_photo_carousel.dart';
import 'package:beninconnect/shared/widgets/post_video_player.dart';
import 'package:flutter/material.dart';

/// Photos ou vidéo d'une publication ; un appui ouvre, un double appui aime.
class PostMediaView extends StatefulWidget {
  const PostMediaView({
    super.key,
    required this.post,
    required this.onPhotoTap,
    required this.onDoubleTap,
  });

  final Post post;

  /// Index de la photo touchée.
  final ValueChanged<int> onPhotoTap;
  final VoidCallback onDoubleTap;

  @override
  State<PostMediaView> createState() => _PostMediaViewState();
}

class _PostMediaViewState extends State<PostMediaView> with SingleTickerProviderStateMixin {
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  int _index = 0;

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _doubleTap() {
    _burst.forward(from: 0);
    widget.onDoubleTap();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    if (post.hasVideo) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: PostVideoPlayer(videoPath: post.videoPath!, thumbnailPath: post.imagePath),
      );
    }
    if (post.photos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GestureDetector(
        onTap: () => widget.onPhotoTap(_index),
        onDoubleTap: _doubleTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PostPhotoCarousel(
              photos: post.photos,
              index: _index,
              onPageChanged: (i) => setState(() => _index = i),
            ),
            LikeBurst(animation: _burst),
          ],
        ),
      ),
    );
  }
}
