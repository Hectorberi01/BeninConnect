import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';

/// Détail d'une offre ; la candidature se fait sur le site de la source.
class JobOffer extends JobOfferSummary {
  const JobOffer({
    required super.id,
    required super.title,
    required super.locationLabel,
    required super.country,
    required super.contractType,
    required super.isRemote,
    required super.publishedAt,
    required super.sourceLabel,
    required super.status,
    required super.isFavorite,
    required this.description,
    required this.applyUrl,
    required this.reportedByMe,
    super.companyName,
    super.companyLogoUrl,
    super.department,
    super.contractLabel,
    this.workingTime,
    this.salaryLabel,
    this.sectorLabel,
    this.closingAt,
  });

  final String description;
  final String applyUrl;
  final bool reportedByMe;
  final String? workingTime;
  final String? salaryLabel;
  final String? sectorLabel;
  final DateTime? closingAt;
}
