/// Chiffre affiché sur l'icône de l'app.
abstract interface class AppBadgeRepository {
  /// 0 : retire le chiffre.
  Future<void> show(int count);
}
