import 'package:beninconnect/features/places/domain/catalog/place_catalog.dart';
import 'package:beninconnect/features/places/domain/entities/city.dart';
import 'package:beninconnect/features/places/domain/entities/geo_point.dart';
import 'package:beninconnect/features/places/domain/rules/place_text.dart';

/// Recherche dans la liste des villes et des pays.
abstract final class Places {
  /// Code du pays saisi (nom, variante ou code à 2 lettres) ; null s'il est inconnu.
  static String? countryCode(String? text) {
    final key = PlaceText.normalize(text ?? '');
    if (key.isEmpty) return null;
    for (final MapEntry(key: code, value: info) in PlaceCatalog.countries.entries) {
      if (key == code.toLowerCase() || [info.name, ...info.aliases].any((n) => PlaceText.normalize(n) == key)) {
        return code;
      }
    }
    return null;
  }

  static String countryName(String code) => PlaceCatalog.countries[code]?.name ?? code;

  /// Ville de la liste correspondant à la saisie (le pays la départage).
  static City? matchCity(String? name, {String? country}) {
    final key = PlaceText.normalize(name ?? '');
    if (key.isEmpty) return null;
    return PlaceCatalog.cities
        .where((c) => PlaceText.normalize(c.name) == key && (country == null || c.country == country))
        .firstOrNull;
  }

  /// Position de la ville si elle est connue dans ce pays, sinon celle de la ville principale du pays ; null sans pays.
  static GeoPoint? coordinates(String city, String? country) {
    if (country == null) return null;
    if (matchCity(city, country: country) case final known?) return (lat: known.lat, lng: known.lng);
    final info = PlaceCatalog.countries[country];
    return info == null ? null : (lat: info.lat, lng: info.lng);
  }

  /// Suggestions pendant la saisie (sans la ville déjà saisie en entier).
  static List<City> suggestCities(String text, {String? country, int limit = 4}) {
    final key = PlaceText.normalize(text);
    if (key.isEmpty) return const [];
    return PlaceCatalog.cities
        .where((c) {
          final name = PlaceText.normalize(c.name);
          return (country == null || c.country == country) && name.startsWith(key) && name != key;
        })
        .take(limit)
        .toList();
  }

  static List<String> suggestCountries(String text, {int limit = 4}) {
    final key = PlaceText.normalize(text);
    if (key.isEmpty) return const [];
    return PlaceCatalog.countries.values
        .map((c) => c.name)
        .where((n) {
          final name = PlaceText.normalize(n);
          return name.startsWith(key) && name != key;
        })
        .take(limit)
        .toList();
  }

  /// Erreur d'un pays non reconnu (le serveur attend un code à 2 lettres).
  static String? countryError(String text) =>
      text.trim().isNotEmpty && countryCode(text) == null ? 'Pays non reconnu (ex. France, Bénin).' : null;
}
