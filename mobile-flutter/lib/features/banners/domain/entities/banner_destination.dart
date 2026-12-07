/// Où mène un bouton ou une image de bannière.
sealed class BannerDestination {
  const BannerDestination();
}

/// Écran de l'app.
class ScreenDestination extends BannerDestination {
  const ScreenDestination(this.route);

  final String route;
}

/// Lien https ouvert dans le navigateur intégré.
class LinkDestination extends BannerDestination {
  const LinkDestination(this.url);

  final String url;
}
