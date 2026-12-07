/// Demande de devis à envoyer.
class NewServiceRequest {
  const NewServiceRequest({required this.offeringId, required this.message, this.preferredDate, this.city});

  final String offeringId;
  final String message;
  final DateTime? preferredDate;
  final String? city;
}
