import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/services/presentation/controllers/provider_favorites_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cœur d'un prestataire (ajout ou retrait des favoris).
class ProviderFavoriteButton extends ConsumerWidget {
  const ProviderFavoriteButton({super.key, required this.providerId, required this.initial});

  final String providerId;

  /// État reçu du serveur.
  final bool initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final favorite = ProviderFavoritesController.isFavorite(
      providerId,
      initial,
      ref.watch(providerFavoritesControllerProvider),
    );
    return IconButton(
      tooltip: favorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: favorite ? colors.error : colors.textSecondary),
      onPressed: () async =>
          showOutcome(await ref.read(providerFavoritesControllerProvider.notifier).toggle(providerId, initial: initial)),
    );
  }
}
