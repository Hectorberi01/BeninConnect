import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/route_alerts/logic/route_alert_actions.dart';
import 'package:beninconnect/features/voyages/presentation/pages/route_alerts/widgets/new_alert_form.dart';
import 'package:beninconnect/features/voyages/presentation/pages/route_alerts/widgets/route_alert_tile.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Alertes de trajet : une notification dès qu'un membre publie un trajet correspondant.
class RouteAlertsPage extends ConsumerWidget {
  const RouteAlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(routeAlertsProvider);
    final max = ref.watch(voyagesInfoProvider).value?.maxAlerts ?? 5;
    final count = alerts.value?.length ?? 0;
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              ScreenHeader(title: 'Alertes de trajet', subtitle: '$count sur $max'),
              Expanded(
                child: switch (alerts) {
                  AsyncData(:final value) => ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 32),
                      children: [
                        if (value.isEmpty)
                          const EmptyStateView(
                            icon: Icons.notifications_none,
                            title: 'Aucune alerte',
                            message: 'Créez une alerte pour être prévenu dès qu’un membre part sur votre itinéraire.',
                          ),
                        for (final a in value)
                          RouteAlertTile(
                            key: ValueKey(a.id),
                            alert: a,
                            onDelete: () async => showOutcome(await RouteAlertActions.delete(ref, a.id)),
                          ),
                        if (value.length < max)
                          NewAlertForm(onCreate: (input) async => showOutcome(await RouteAlertActions.create(ref, input)))
                        else
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: MutedText('$max alertes au plus : supprimez-en une pour en créer une autre.'),
                          ),
                      ],
                    ),
                  AsyncError(:final error) => Center(
                      child: ErrorStateView(
                        message: AppException.messageOf(error),
                        onRetry: () => ref.invalidate(routeAlertsProvider),
                      ),
                    ),
                  _ => const LoadingView(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
