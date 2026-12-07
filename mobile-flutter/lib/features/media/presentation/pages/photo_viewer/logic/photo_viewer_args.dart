/// Photos à afficher en plein écran et photo de départ.
class PhotoViewerArgs {
  const PhotoViewerArgs({required this.paths, this.initialIndex = 0});

  final List<String> paths;
  final int initialIndex;
}
