import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_status.dart';

JobOfferSummary jobFixture({
  String id = 'j1',
  String locationLabel = 'Paris',
  String country = 'FR',
  JobContract contract = JobContract.cdi,
  String? contractLabel,
  String sourceLabel = 'France Travail',
  JobStatus status = JobStatus.active,
  bool isFavorite = false,
}) =>
    JobOfferSummary(
      id: id,
      title: 'Développeur',
      locationLabel: locationLabel,
      country: country,
      contractType: contract,
      contractLabel: contractLabel,
      isRemote: false,
      publishedAt: DateTime(2026, 12),
      sourceLabel: sourceLabel,
      status: status,
      isFavorite: isFavorite,
    );
