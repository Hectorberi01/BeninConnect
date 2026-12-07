/// Alerte : notification dès qu'un trajet correspondant est publié.
class RouteAlert {
  const RouteAlert({
    required this.id,
    required this.fromCountry,
    required this.toCountry,
    this.fromCity,
    this.toCity,
    this.before,
  });

  final String id;
  final String fromCountry;
  final String? fromCity;
  final String toCountry;
  final String? toCity;

  /// Départs jusqu'à ce jour ; null : toutes dates.
  final DateTime? before;
}
