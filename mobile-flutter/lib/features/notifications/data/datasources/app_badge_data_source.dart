import 'package:app_badge_plus/app_badge_plus.dart';

/// Pastille de l'icône (iOS et lanceurs Android compatibles).
class AppBadgeDataSource {
  bool? _supported;

  Future<void> show(int count) async {
    try {
      _supported ??= await AppBadgePlus.isSupported();
      if (_supported!) await AppBadgePlus.updateBadge(count);
    } catch (_) {
      // Lanceur sans pastille : rien à faire.
      _supported = false;
    }
  }
}
