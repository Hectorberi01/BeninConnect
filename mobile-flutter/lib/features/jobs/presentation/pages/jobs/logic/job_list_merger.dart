import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';

/// Ajoute une page sans doublon (une offre peut glisser d'une page à l'autre).
abstract final class JobListMerger {
  static List<JobOfferSummary> append(List<JobOfferSummary> current, List<JobOfferSummary> page) {
    final seen = {for (final j in current) j.id};
    return [...current, for (final j in page) if (seen.add(j.id)) j];
  }
}
