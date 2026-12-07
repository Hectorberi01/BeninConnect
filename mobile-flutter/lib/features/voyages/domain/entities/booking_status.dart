/// État d'une réservation de kilos.
enum BookingStatus {
  pending('Pending', 'En attente'),
  accepted('Accepted', 'Acceptée'),
  declined('Declined', 'Refusée'),
  cancelled('Cancelled', 'Annulée'),
  delivered('Delivered', 'Livrée'),
  disputed('Disputed', 'Litige');

  const BookingStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static BookingStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => pending);
}
