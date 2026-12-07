/// Lien utile (douanes).
typedef VoyageLink = ({String label, String url});

/// Textes et limites fournis par le serveur.
class VoyagesInfo {
  const VoyagesInfo({
    required this.intermediation,
    required this.travelerResponsibility,
    required this.prohibitedItems,
    required this.travelerAdvice,
    required this.customsLinks,
    this.maxDaysAhead = 90,
    this.minBookingKg = 0.5,
    this.maxBookingKg = 50,
    this.maxCapacityKg = 100,
    this.maxAlerts = 5,
  });

  final String intermediation;
  final String travelerResponsibility;
  final List<String> prohibitedItems;
  final List<String> travelerAdvice;
  final List<VoyageLink> customsLinks;
  final int maxDaysAhead;
  final double minBookingKg;
  final double maxBookingKg;
  final double maxCapacityKg;
  final int maxAlerts;
}
