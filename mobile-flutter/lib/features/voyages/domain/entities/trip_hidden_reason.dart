/// Masquage par la modération (none : visible).
enum TripHiddenReason {
  none('None'),
  reports('Reports'),
  admin('Admin'),
  suspended('Suspended');

  const TripHiddenReason(this.apiValue);

  final String apiValue;

  static TripHiddenReason fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => none);
}
