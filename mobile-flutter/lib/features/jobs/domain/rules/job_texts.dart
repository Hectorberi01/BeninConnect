import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';

/// Textes des offres d'emploi.
abstract final class JobTexts {
  static const _countries = {
    'FR': 'France', 'BJ': 'Bénin', 'TG': 'Togo', 'NG': 'Nigeria', 'NE': 'Niger', 'BF': 'Burkina Faso',
    'GH': 'Ghana', 'CI': "Côte d'Ivoire", 'SN': 'Sénégal', 'ML': 'Mali', 'GN': 'Guinée', 'CM': 'Cameroun',
    'BE': 'Belgique', 'CH': 'Suisse', 'CA': 'Canada', 'US': 'États-Unis', 'GB': 'Royaume-Uni',
  };

  /// Motifs de signalement proposés.
  static const reportReasons = [
    'Arnaque ou demande d’argent',
    'Offre trompeuse ou fausse',
    'Contenu discriminatoire',
    'Lien cassé ou offre pourvue',
  ];

  static String countryName(String code) => _countries[code] ?? code;

  /// Libellé de la source s'il est court (type « Autre »), sinon le type.
  static String contract(JobOfferSummary job) =>
      job.contractType == JobContract.autre && (job.contractLabel?.length ?? 99) <= 24
          ? job.contractLabel!
          : job.contractType.label;

  /// « ReliefWeb · ONG » → « ReliefWeb » (bouton Postuler).
  static String sourceName(JobOfferSummary job) => job.sourceLabel.split(' · ').first;

  /// Lieu affiché, ou le pays.
  static String location(JobOfferSummary job) =>
      job.locationLabel.isNotEmpty ? job.locationLabel : (job.country.isEmpty ? '' : countryName(job.country));
}
