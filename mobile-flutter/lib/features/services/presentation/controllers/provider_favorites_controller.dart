import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final providerFavoritesControllerProvider =
    NotifierProvider<ProviderFavoritesController, Map<String, bool>>(ProviderFavoritesController.new);

/// Favoris changés pendant la session : listes et fiche les affichent tout de suite.
class ProviderFavoritesController extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  static bool isFavorite(String id, bool initial, Map<String, bool> changes) => changes[id] ?? initial;

  /// Mise à jour immédiate, annulée si l'API refuse.
  Future<ActionOutcome> toggle(String id, {required bool initial}) async {
    final favorite = !isFavorite(id, initial, state);
    state = {...state, id: favorite};
    try {
      await ref.read(setProviderFavoriteProvider)(id, favorite: favorite);
      ref.invalidate(favoriteProvidersProvider);
      return ActionOutcome.success(favorite ? 'Prestataire ajouté à vos favoris.' : 'Prestataire retiré de vos favoris.');
    } catch (error) {
      state = {...state, id: !favorite};
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
