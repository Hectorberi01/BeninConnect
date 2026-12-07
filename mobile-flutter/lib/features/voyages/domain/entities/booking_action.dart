/// Réponse à une réservation (segment de l'URL).
enum BookingAction {
  accept('accept'),
  decline('decline'),
  cancel('cancel');

  const BookingAction(this.apiValue);

  final String apiValue;
}
