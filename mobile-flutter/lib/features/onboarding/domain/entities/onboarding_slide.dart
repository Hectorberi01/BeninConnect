/// Étape de la présentation de l'application.
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.imagePath,
  });

  final String title;
  final String description;

  /// Chemin d'image (résolu par AppImage).
  final String imagePath;
}
