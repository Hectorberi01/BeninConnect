import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_favorites_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Marque-page d'une offre (ajout ou retrait des favoris).
class JobFavoriteButton extends ConsumerWidget {
  const JobFavoriteButton({super.key, required this.job});

  final JobOfferSummary job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final favorite = JobFavoritesController.isFavorite(job, ref.watch(jobFavoritesControllerProvider));
    return IconButton(
      tooltip: favorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      icon: Icon(favorite ? Icons.bookmark : Icons.bookmark_border, color: favorite ? colors.primary : colors.textSecondary),
      onPressed: () async {
        final outcome = await ref.read(jobFavoritesControllerProvider.notifier).toggle(job);
        AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
      },
    );
  }
}
