import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Photo seule (4:3) ou carrousel carré avec compteur et points.
class PostPhotoCarousel extends StatelessWidget {
  const PostPhotoCarousel({
    super.key,
    required this.photos,
    required this.index,
    required this.onPageChanged,
  });

  final List<String> photos;
  final int index;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (photos.length == 1) {
      return AspectRatio(aspectRatio: 4 / 3, child: AppImage(path: photos.first));
    }
    final colors = context.colors;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: [
              PageView.builder(
                itemCount: photos.length,
                onPageChanged: onPageChanged,
                itemBuilder: (_, i) => AppImage(path: photos[i], semanticLabel: 'Photo ${i + 1} sur ${photos.length}'),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0x8C000000), borderRadius: BorderRadius.circular(12)),
                  child: Text('${index + 1}/${photos.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < photos.length; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == index ? colors.primary : colors.border,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
