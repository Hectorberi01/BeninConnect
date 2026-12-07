/// Statut juridique du prestataire.
enum LegalStatus {
  individual('Individual', 'Particulier'),
  microEntrepreneur('MicroEntrepreneur', 'Micro-entrepreneur'),
  company('Company', 'Société');

  const LegalStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static LegalStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => individual);
}
