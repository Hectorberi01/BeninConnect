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
}
