import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Photo entière à l'écran, zoom au pincement.
class ZoomablePhoto extends StatelessWidget {
  const ZoomablePhoto({super.key, required this.path, required this.onZoomChanged});

  final String path;
  final ValueChanged<bool> onZoomChanged;

  @override
  Widget build(BuildContext context) {
    final transformation = TransformationController();
    return InteractiveViewer(
      transformationController: transformation,
      minScale: 1,
      maxScale: 4,
      onInteractionEnd: (_) => onZoomChanged(transformation.value.getMaxScaleOnAxis() > 1.01),
      child: Center(child: AppImage(path: path, fit: BoxFit.contain, semanticLabel: 'Photo')),
    );
  }
}
