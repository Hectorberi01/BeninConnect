/// Badge de vérification.
enum VerificationLevel {
  none('None'),
  identity('Identity'),
  pro('Pro');

  const VerificationLevel(this.apiValue);

  final String apiValue;

  static VerificationLevel fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => none);
}
