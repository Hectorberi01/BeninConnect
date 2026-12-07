/// Type de prix d'une offre.
enum PriceType {
  from('From', 'À partir de'),
  fixed('Fixed', 'Fixe'),
  hourly('Hourly', 'À l’heure'),
  quote('Quote', 'Sur devis');

  const PriceType(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PriceType fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => quote);
}
