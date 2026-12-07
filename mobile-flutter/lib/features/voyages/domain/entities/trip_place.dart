/// Lieu de recherche : un pays entier (city null) ou une ville.
class TripPlace {
  const TripPlace({required this.country, this.city});

  /// Code à 2 lettres ; vide si seule la ville est connue.
  final String country;
  final String? city;
}
