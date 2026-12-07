import 'package:beninconnect/features/banners/di/banners_providers.dart';
import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bannières actives du tableau de bord (le serveur filtre les masquées et hors dates) ; vide en cas d'erreur.
final homeBannersProvider = FutureProvider.autoDispose<List<HomeBanner>>((ref) async {
  try {
    return await ref.watch(getHomeBannersProvider)();
  } catch (_) {
    return const [];
  }
});
