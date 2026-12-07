/// Format imposé au recadrage : photo de profil carrée, couverture en 16:9.
enum PhotoFrame {
  square(1, 1),
  wide(16, 9);

  const PhotoFrame(this.width, this.height);

  final int width;
  final int height;
}
