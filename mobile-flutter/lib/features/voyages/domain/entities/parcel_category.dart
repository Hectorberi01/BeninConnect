/// Type de colis.
enum ParcelCategory {
  documents('Documents', 'Documents'),
  clothes('Clothes', 'Vêtements'),
  dryFood('DryFood', 'Alimentaire sec'),
  electronics('Electronics', 'Électronique'),
  cosmetics('Cosmetics', 'Cosmétiques'),
  other('Other', 'Autre');

  const ParcelCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ParcelCategory fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => other);
}
