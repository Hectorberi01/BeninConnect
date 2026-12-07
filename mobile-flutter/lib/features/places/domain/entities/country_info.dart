/// Pays reconnu : nom affiché, variantes acceptées, position de sa ville principale.
class CountryInfo {
  const CountryInfo({required this.name, required this.lat, required this.lng, this.aliases = const []});

  final String name;
  final double lat;
  final double lng;
  final List<String> aliases;
}
