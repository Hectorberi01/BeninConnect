/// Valeur d'un filtre et nombre d'offres correspondantes.
class LabelCount {
  const LabelCount(this.label, this.count);

  final String label;
  final int count;
}

/// Pays et contrats disponibles, avec leur nombre d'offres.
class JobFacets {
  const JobFacets({this.total = 0, this.remote = 0, this.countries = const [], this.contracts = const []});

  final int total;
  final int remote;
  final List<LabelCount> countries;
  final List<LabelCount> contracts;
}
