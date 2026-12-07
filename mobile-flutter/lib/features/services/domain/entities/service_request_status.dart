/// État d'une demande de devis.
enum ServiceRequestStatus {
  sent('Sent', 'Envoyée'),
  viewed('Viewed', 'Vue'),
  accepted('Accepted', 'Acceptée'),
  declined('Declined', 'Refusée'),
  completed('Completed', 'Terminée'),
  cancelled('Cancelled', 'Annulée');

  const ServiceRequestStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ServiceRequestStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => sent);
}
