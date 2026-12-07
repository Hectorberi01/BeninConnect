/// Couvertures de profil proposées (images embarquées, mêmes chemins que l'API).
abstract final class ProfileCoverPresets {
  static final paths = [for (var i = 1; i <= 6; i++) 'Profile/cover_${i.toString().padLeft(2, '0')}.jpg'];
}
