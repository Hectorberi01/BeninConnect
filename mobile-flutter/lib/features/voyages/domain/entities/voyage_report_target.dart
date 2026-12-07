/// Élément signalé.
enum VoyageReportTarget {
  trip('Trip'),
  booking('Booking'),
  review('Review');

  const VoyageReportTarget(this.apiValue);

  final String apiValue;

  static VoyageReportTarget fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => trip);
}
