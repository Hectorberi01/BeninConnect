/// État d'un trajet.
enum TripStatus {
  open('Open', 'Ouvert'),
  full('Full', 'Complet'),
  departed('Departed', 'Parti'),
  cancelled('Cancelled', 'Annulé');

  const TripStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static TripStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => open);
}
