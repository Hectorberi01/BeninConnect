import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';

/// Page de résultats ; nextCursor null : dernière page.
class JobPage {
  const JobPage({required this.items, this.nextCursor});

  final List<JobOfferSummary> items;
  final String? nextCursor;
}
