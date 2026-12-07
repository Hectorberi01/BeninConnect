/// Couvertures proposées (images embarquées, mêmes chemins que l'API).
abstract final class CoverPresets {
  static final paths = [
    for (var i = 1; i <= 15; i++) 'Covers/community_${i.toString().padLeft(2, '0')}.jpg',
  ];
}
