import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';

/// Recherche d'offres ; null : pas de filtre.
class JobFilter {
  const JobFilter({this.query, this.country, this.contract, this.remoteOnly = false});

  final String? query;
  final String? country;
  final JobContract? contract;
  final bool remoteOnly;

  bool get isEmpty => (query ?? '').isEmpty && country == null && contract == null && !remoteOnly;

  JobFilter copyWith({
    String? Function()? query,
    String? Function()? country,
    JobContract? Function()? contract,
    bool? remoteOnly,
  }) =>
      JobFilter(
        query: query == null ? this.query : query(),
        country: country == null ? this.country : country(),
        contract: contract == null ? this.contract : contract(),
        remoteOnly: remoteOnly ?? this.remoteOnly,
      );
}
