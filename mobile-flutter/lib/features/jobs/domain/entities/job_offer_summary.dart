import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_status.dart';

/// Offre d'emploi d'une source externe (France Travail, ReliefWeb…), en liste.
class JobOfferSummary {
  const JobOfferSummary({
    required this.id,
    required this.title,
    required this.locationLabel,
    required this.country,
    required this.contractType,
    required this.isRemote,
    required this.publishedAt,
    required this.sourceLabel,
    required this.status,
    required this.isFavorite,
    this.companyName,
    this.companyLogoUrl,
    this.department,
    this.contractLabel,
  });

  final String id;
  final String title;
  final String locationLabel;

  /// Code ISO (« FR », « BJ »).
  final String country;
  final JobContract contractType;

  /// Libellé de la source quand le type est « Autre ».
  final String? contractLabel;
  final bool isRemote;
  final DateTime publishedAt;

  /// « France Travail », « ReliefWeb · ONG ».
  final String sourceLabel;
  final JobStatus status;
  final bool isFavorite;
  final String? companyName;
  final String? companyLogoUrl;
  final String? department;

  bool get isExpired => status == JobStatus.expired;
}
