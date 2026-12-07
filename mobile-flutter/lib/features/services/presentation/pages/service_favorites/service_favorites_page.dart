import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/presentation/controllers/provider_favorites_controller.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/provider_card_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Prestataires mis en favori (retirés dès qu'on touche le cœur).
class ServiceFavoritesPage extends ConsumerWidget {
  const ServiceFavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteProvidersProvider);
    final changes = ref.watch(providerFavoritesControllerProvider);
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Prestataires favoris'),
            Expanded(
              child: switch (favorites) {
                AsyncData(:final value) => () {
                    final items = [
                      for (final p in value)
                        if (ProviderFavoritesController.isFavorite(p.id, p.isFavorite, changes)) p,
                    ];
                    return RefreshIndicator(
                      onRefresh: () => ref.refresh(favoriteProvidersProvider.future),
                      child: ListView(
                        padding: EdgeInsets.only(top: 12, bottom: MediaQuery.paddingOf(context).bottom + 24),
                        children: [
                          if (items.isEmpty)
                            EmptyStateView(
                              icon: Icons.favorite_border,
                              title: 'Aucun favori',
                              message: 'Touchez le cœur d’un prestataire pour le retrouver ici.',
                              actionLabel: 'Trouver un prestataire',
                              onAction: () => context.pushReplacement(AppRoutes.services),
                            ),
                          for (final p in items) ProviderCardView(key: ValueKey(p.id), provider: p),
                        ],
                      ),
                    );
                  }(),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(favoriteProvidersProvider),
                    ),
                  ),
                _ => const LoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
