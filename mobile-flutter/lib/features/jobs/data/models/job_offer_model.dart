import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_status.dart';

/// Conversion JSON des offres d'emploi.
abstract final class JobOfferModel {
  static JobOfferSummary summaryFromJson(Map<String, Object?> json) => JobOfferSummary(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        locationLabel: json['locationLabel'] as String? ?? '',
        country: json['country'] as String? ?? '',
        contractType: JobContract.fromApi(json['contractType']),
        contractLabel: json['contractLabel'] as String?,
        isRemote: json['isRemote'] as bool? ?? false,
        publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ?? DateTime.now(),
        sourceLabel: json['sourceLabel'] as String? ?? '',
        status: JobStatus.fromApi(json['status']),
        isFavorite: json['isFavorite'] as bool? ?? false,
        companyName: json['companyName'] as String?,
        companyLogoUrl: json['companyLogoUrl'] as String?,
        department: json['department'] as String?,
      );

  static JobOffer offerFromJson(Map<String, Object?> json) => JobOffer(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        locationLabel: json['locationLabel'] as String? ?? '',
        country: json['country'] as String? ?? '',
        contractType: JobContract.fromApi(json['contractType']),
        contractLabel: json['contractLabel'] as String?,
        isRemote: json['isRemote'] as bool? ?? false,
        publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ?? DateTime.now(),
        sourceLabel: json['sourceLabel'] as String? ?? '',
        status: JobStatus.fromApi(json['status']),
        isFavorite: json['isFavorite'] as bool? ?? false,
        companyName: json['companyName'] as String?,
        companyLogoUrl: json['companyLogoUrl'] as String?,
        department: json['department'] as String?,
        description: json['description'] as String? ?? '',
        applyUrl: json['applyUrl'] as String? ?? '',
        reportedByMe: json['reportedByMe'] as bool? ?? false,
        workingTime: json['workingTime'] as String?,
        salaryLabel: json['salaryLabel'] as String?,
        sectorLabel: json['sectorLabel'] as String?,
        closingAt: DateTime.tryParse(json['closingAt'] as String? ?? ''),
      );

  static List<JobOfferSummary> summariesFromJson(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(summaryFromJson).toList();

  static JobPage pageFromJson(Map<String, Object?> json) =>
      JobPage(items: summariesFromJson(json['items']), nextCursor: json['nextCursor'] as String?);

  static JobFacets facetsFromJson(Map<String, Object?> json) {
    List<LabelCount> counts(Object? value) => (value as List<Object?>? ?? const [])
        .cast<Map<String, Object?>>()
        .map((c) => LabelCount(c['label'] as String? ?? '', (c['count'] as num?)?.toInt() ?? 0))
        .toList();
    return JobFacets(
      total: (json['total'] as num?)?.toInt() ?? 0,
      remote: (json['remote'] as num?)?.toInt() ?? 0,
      countries: counts(json['countries']),
      contracts: counts(json['contracts']),
    );
  }
}
