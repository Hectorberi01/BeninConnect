import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/jobs/di/jobs_providers.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jobFavoritesControllerProvider =
    NotifierProvider<JobFavoritesController, Map<String, bool>>(JobFavoritesController.new);

/// Favoris changés pendant la session : listes, détail et accueil les affichent tout de suite.
class JobFavoritesController extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  static bool isFavorite(JobOfferSummary job, Map<String, bool> changes) => changes[job.id] ?? job.isFavorite;

  /// Mise à jour immédiate, annulée si l'API refuse.
  Future<ActionOutcome> toggle(JobOfferSummary job) async {
    final favorite = !isFavorite(job, state);
    state = {...state, job.id: favorite};
    try {
      await ref.read(setJobFavoriteProvider)(job.id, favorite: favorite);
      return ActionOutcome.success(favorite ? 'Offre ajoutée à vos favoris.' : 'Offre retirée de vos favoris.');
    } catch (error) {
      state = {...state, job.id: !favorite};
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
