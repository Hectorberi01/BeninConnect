import 'package:beninconnect/features/voyages/presentation/controllers/voyages_enabled_provider.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Écrans Voyages : affichés seulement quand l'équipe a ouvert le module.
class VoyagesGate extends ConsumerWidget {
  const VoyagesGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(voyagesEnabledProvider);
    if (enabled.value ?? false) return child;
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Voyages'),
            Expanded(
              child: enabled.isLoading
                  ? const LoadingView()
                  : const Center(
                      child: EmptyStateView(
                        icon: Icons.flight_outlined,
                        title: 'Bientôt disponible',
                        message: 'Ce service n’est pas encore ouvert. Revenez prochainement.',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
