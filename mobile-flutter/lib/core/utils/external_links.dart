import 'package:url_launcher/url_launcher.dart';

/// Ouvre un lien externe dans le navigateur intégré.
abstract final class ExternalLinks {
  static Future<void> open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      // Aucun navigateur disponible : on ignore.
    }
  }

  /// Fiche du store, ouverte dans l'app App Store / Play Store.
  static Future<void> openStore(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // Pas de store (simulateur) : on ignore.
    }
  }

  /// Appel téléphonique (espaces et ponctuation retirés).
  static Future<void> call(String phone) async {
    try {
      await launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^+\d]'), '')));
    } catch (_) {
      // Pas de téléphone (tablette, simulateur) : on ignore.
    }
  }
}
