import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_enabled_provider.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_list_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Raccourcis : espace prestataire, demandes, favoris, voyages (si ouverts), offres d'emploi.
class ProfileActivitiesCard extends ConsumerWidget {
  const ProfileActivitiesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voyages = ref.watch(voyagesEnabledProvider).value ?? false;
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          AppListRow(
            icon: Icons.work_outline,
            label: 'Mon espace prestataire',
            onTap: () => context.push(AppRoutes.providerSpace),
          ),
          AppListRow(
            icon: Icons.assignment_outlined,
            label: 'Mes demandes de services',
            onTap: () => context.push(AppRoutes.serviceRequests()),
          ),
          AppListRow(
            icon: Icons.favorite_border,
            label: 'Prestataires favoris',
            onTap: () => context.push(AppRoutes.serviceFavorites),
          ),
          if (voyages)
            AppListRow(
              icon: Icons.flight_outlined,
              label: 'Mes voyages et envois',
              onTap: () => context.push(AppRoutes.voyagesMine()),
            ),
          AppListRow(
            icon: Icons.bookmarks_outlined,
            label: "Offres d'emploi favorites",
            onTap: () => context.push(AppRoutes.jobFavorites),
            last: true,
          ),
        ],
      ),
    );
  }
}
