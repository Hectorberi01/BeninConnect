/// Vérification d'un justificatif.
enum DocumentStatus {
  pending('Pending', 'À vérifier'),
  approved('Approved', 'Validé'),
  rejected('Rejected', 'Refusé');

  const DocumentStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static DocumentStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => pending);
}
