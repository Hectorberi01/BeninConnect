import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/shared/widgets/post_photo_carousel.dart';
import 'package:beninconnect/shared/widgets/post_video_thumbnail.dart';
import 'package:flutter/material.dart';

/// Photos ou vidéo d'une publication ; double appui pour aimer.
class PostMediaView extends StatelessWidget {
  const PostMediaView({super.key, required this.post, required this.onDoubleTap});

  final Post post;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final Widget? media = post.hasVideo
        ? PostVideoThumbnail(thumbnailPath: post.imagePath)
        : post.photos.isNotEmpty
            ? PostPhotoCarousel(photos: post.photos)
            : null;
    if (media == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GestureDetector(onDoubleTap: onDoubleTap, child: media),
    );
  }
}
