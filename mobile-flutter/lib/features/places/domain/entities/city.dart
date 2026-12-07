/// Ville de la liste, avec la position approximative de son centre.
class City {
  const City({required this.name, required this.country, required this.lat, required this.lng});

  final String name;

  /// Code à 2 lettres (« FR », « BJ »).
  final String country;
  final double lat;
  final double lng;
}
