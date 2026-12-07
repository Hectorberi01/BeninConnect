/// Devise du prix au kilo.
enum TripCurrency {
  eur('EUR', 'Euros'),
  xof('XOF', 'FCFA');

  const TripCurrency(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static TripCurrency fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => eur);
}
