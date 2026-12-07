/// Type de justificatif.
enum DocumentKind {
  identity('Identity', "Pièce d'identité"),
  qualification('Qualification', 'Diplôme ou qualification'),
  registration('Registration', 'Inscription au registre (Kbis, Sirene, IFU)');

  const DocumentKind(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static DocumentKind fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => identity);
}
