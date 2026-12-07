/// Type de contrat (mêmes valeurs que l'API).
enum JobContract {
  cdi('Cdi', 'CDI'),
  cdd('Cdd', 'CDD'),
  interim('Interim', 'Intérim'),
  stage('Stage', 'Stage'),
  alternance('Alternance', 'Alternance'),
  freelance('Freelance', 'Freelance'),
  autre('Autre', 'Autre');

  const JobContract(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static JobContract fromApi(Object? value) => values.firstWhere((c) => c.apiValue == value, orElse: () => autre);

  static JobContract? tryParse(String value) => values.where((c) => c.apiValue == value).firstOrNull;
}
