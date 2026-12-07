import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/widgets/photo_viewer_top_bar.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/widgets/zoomable_photo.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Photos en plein écran : défilement, zoom, fermeture.
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({super.key, required this.args});

  final PhotoViewerArgs args;

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late int _index = widget.args.initialIndex;
  late final _pages = PageController(initialPage: widget.args.initialIndex);
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paths = widget.args.paths;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            // Photo agrandie : le glissement déplace la photo, pas la page.
            physics: _zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
            itemCount: paths.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => ZoomablePhoto(
              path: paths[i],
              onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
            ),
          ),
          PhotoViewerTopBar(index: _index, count: paths.length, onClose: () => context.pop()),
        ],
      ),
    );
  }
}
