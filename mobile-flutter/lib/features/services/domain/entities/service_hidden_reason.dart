/// Raison du masquage (none : visible).
enum ServiceHiddenReason {
  none('None'),
  alertKeyword('AlertKeyword'),
  reports('Reports'),
  admin('Admin');

  const ServiceHiddenReason(this.apiValue);

  final String apiValue;

  static ServiceHiddenReason fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => none);
}
