import 'package:beninconnect/core/ui/visible_fraction.dart';
import 'package:beninconnect/core/utils/media_resolver.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Vidéo d'une publication : miniature, puis lecteur créé au toucher (rien n'est téléchargé avant).
/// Mise en pause hors écran, sous une autre page et quand l'app passe en arrière-plan.
class PostVideoPlayer extends StatefulWidget {
  const PostVideoPlayer({super.key, required this.videoPath, required this.thumbnailPath});

  final String videoPath;
  final String? thumbnailPath;

  @override
  State<PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<PostVideoPlayer> {
  /// Une seule vidéo en lecture dans toute l'application.
  static VideoPlayerController? _current;

  VideoPlayerController? _controller;
  bool _failed = false;
  ScrollPosition? _scroll;
  late final AppLifecycleListener _lifecycle;

  // Moins de la moitié visible : pause.
  static const _minVisible = 0.5;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause, onPause: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scroll) {
      _scroll?.removeListener(_onScroll);
      _scroll = position?..addListener(_onScroll);
    }
    // Page recouverte ou onglet masqué.
    if (!TickerMode.valuesOf(context).enabled) WidgetsBinding.instance.addPostFrameCallback((_) => _pause());
  }

  void _onScroll() {
    final controller = _controller;
    if (controller == null || !controller.value.isPlaying) return;
    if (VisibleFraction.of(context) < _minVisible) _pause();
  }

  void _pause() {
    final controller = _controller;
    if (controller == null || !controller.value.isPlaying) return;
    controller.pause();
    if (mounted) setState(() {});
  }

  Future<void> _start() async {
    final media = MediaResolver.resolve(widget.videoPath);
    if (media is! NetworkMedia) return setState(() => _failed = true);
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(media.url),
      httpHeaders: const {'ngrok-skip-browser-warning': '1'},
    );
    setState(() => _controller = controller);
    try {
      await controller.initialize();
      if (!mounted) return;
      _takeOver(controller);
      await controller.play();
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _takeOver(VideoPlayerController controller) {
    if (_current != null && _current != controller) _current!.pause();
    _current = controller;
  }

  void _togglePlay() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      _takeOver(controller);
      controller.play();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _scroll?.removeListener(_onScroll);
    _lifecycle.dispose();
    if (_current == _controller) _current = null;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (ready)
              GestureDetector(
                onTap: _togglePlay,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              )
            else
              AppImage(path: widget.thumbnailPath),
            if (ready)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: VideoProgressIndicator(controller, allowScrubbing: true),
              ),
            if (!ready || !controller.value.isPlaying)
              Center(child: _centerIcon(loading: controller != null && !ready && !_failed)),
          ],
        ),
      ),
    );
  }

  Widget _centerIcon({required bool loading}) {
    if (_failed) return const Icon(Icons.error_outline, color: Colors.white, size: 40);
    if (loading) return const CircularProgressIndicator(color: Colors.white);
    return Semantics(
      button: true,
      label: 'Lire la vidéo',
      child: GestureDetector(
        onTap: _controller == null ? _start : _togglePlay,
        child: Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(color: Color(0x8C000000), shape: BoxShape.circle),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
        ),
      ),
    );
  }
}
