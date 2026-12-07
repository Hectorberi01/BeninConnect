import 'package:beninconnect/features/banners/domain/entities/banner_action.dart';

/// Bannière d'accueil publiée dans la console (image 16:9, texte compris).
class HomeBanner {
  const HomeBanner({required this.id, required this.title, required this.imagePath, this.target, this.actions = const []});

  final String id;

  /// Lu par les lecteurs d'écran.
  final String title;
  final String imagePath;

  /// Destination en touchant l'image ; null : image seule.
  final String? target;
  final List<BannerAction> actions;
}
