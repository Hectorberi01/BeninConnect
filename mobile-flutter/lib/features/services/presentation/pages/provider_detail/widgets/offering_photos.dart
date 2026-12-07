import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Photos des réalisations en rangée ; un appui les ouvre en grand.
class OfferingPhotos extends StatelessWidget {
  const OfferingPhotos({super.key, required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => Semantics(
          button: true,
          label: 'Agrandir la réalisation',
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.photos, extra: PhotoViewerArgs(paths: paths, initialIndex: index)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(width: 110, height: 110, child: AppImage(path: paths[index])),
            ),
          ),
        ),
      ),
    );
  }
}
