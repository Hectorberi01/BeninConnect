/// Choix proposés dans la recherche de prestataires.
abstract final class ServiceFilters {
  static const radii = [5, 10, 25, 50];

  /// null : tous les prix.
  static const priceMaxima = <int?>[null, 30, 50, 100, 200];

  /// Rayon de la recherche « près de » sur l'accueil Services.
  static const nearbyRadiusKm = 30;
}
