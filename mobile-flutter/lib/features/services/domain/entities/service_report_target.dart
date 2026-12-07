/// Élément signalé.
enum ServiceReportTarget {
  profile('Profile'),
  offering('Offering'),
  review('Review');

  const ServiceReportTarget(this.apiValue);

  final String apiValue;

  static ServiceReportTarget fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => profile);
}
