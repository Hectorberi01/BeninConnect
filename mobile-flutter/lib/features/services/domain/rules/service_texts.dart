import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/request_action.dart';

/// Textes des services.
abstract final class ServiceTexts {
  /// 90 → « 1 h 30 », 45 → « 45 min ».
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final rest = minutes % 60;
    return '${minutes ~/ 60} h${rest == 0 ? '' : ' ${rest.toString().padLeft(2, '0')}'}';
  }

  /// « Awa Dossou » → « AD ».
  static String initials(String name) => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  static String? responseTime(int? minutes) => switch (minutes) {
        null => null,
        < 60 => 'Répond en moins d’une heure',
        < 24 * 60 => 'Répond en ${(minutes / 60).round()} h environ',
        _ => 'Répond en quelques jours',
      };

  /// « 4.5 (12) » ou « Nouveau ».
  static String rating(double average, int count) =>
      count == 0 ? 'Nouveau' : '${average.toStringAsFixed(1)} ($count)';

  static String providerCount(int total) => switch (total) {
        0 => 'Aucun prestataire',
        1 => '1 prestataire',
        _ => '$total prestataires',
      };

  static String statusLabel(ProviderStatus status) => switch (status) {
        ProviderStatus.draft => 'Brouillon',
        ProviderStatus.pendingReview => 'En vérification',
        ProviderStatus.active => 'En ligne',
        ProviderStatus.suspended => 'Suspendu',
      };

  static String statusText(ProviderStatus status) => switch (status) {
        ProviderStatus.draft => 'Complétez votre profil et ajoutez une offre, puis envoyez-le en vérification.',
        ProviderStatus.pendingReview => 'Notre équipe vérifie votre profil. Vous serez prévenu dès sa mise en ligne.',
        ProviderStatus.active => 'Les membres peuvent vous trouver et vous envoyer des demandes.',
        ProviderStatus.suspended => 'Votre profil n’est plus visible. Contactez l’équipe BéninConnect.',
      };

  static String actionDone(RequestAction action) => switch (action) {
        RequestAction.accept => 'Demande acceptée.',
        RequestAction.decline => 'Demande refusée.',
        RequestAction.complete => 'Prestation marquée comme terminée.',
        RequestAction.cancel => 'Demande annulée.',
      };

  static const reportReasons = ['Arnaque ou demande d’argent', 'Contenu trompeur', 'Propos inappropriés', 'Autre raison'];

  /// Motifs de refus proposés (null : sans motif).
  static const declineReasons = ['Pas disponible à cette date', 'Hors de ma zone d’intervention'];

  static const ratingLabels = ['Touchez une étoile', 'Très décevant', 'Décevant', 'Correct', 'Bien', 'Excellent'];

  static const introSteps = [
    'Votre présentation et votre photo',
    'Votre zone d’intervention',
    'Votre statut (particulier ou professionnel)',
    'Votre première offre',
    'Vérification par l’équipe',
  ];
}
