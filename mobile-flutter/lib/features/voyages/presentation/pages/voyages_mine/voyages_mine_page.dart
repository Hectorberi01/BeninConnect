import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/widgets/booking_card.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/widgets/my_trip_block.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Mes voyages (réservations reçues) et mes envois (code de remise, avis).
class VoyagesMinePage extends StatefulWidget {
  const VoyagesMinePage({super.key, this.sent = false});

  final bool sent;

  @override
  State<VoyagesMinePage> createState() => _VoyagesMinePageState();
}

class _VoyagesMinePageState extends State<VoyagesMinePage> {
  late var _sent = widget.sent;

  @override
  Widget build(BuildContext context) {
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              const ScreenHeader(title: 'Mes voyages et envois'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: SegmentedControl<bool>(
                  value: _sent,
                  options: const [
                    SelectOption(value: false, label: 'Mes voyages'),
                    SelectOption(value: true, label: 'Mes envois'),
                  ],
                  onChanged: (value) => setState(() => _sent = value),
                ),
              ),
              Expanded(child: _sent ? const _SentList() : const _TripsList()),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripsList extends ConsumerWidget {
  const _TripsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(myTripsProvider)) {
      AsyncData(:final value) => RefreshIndicator(
          onRefresh: () => ref.refresh(myTripsProvider.future),
          child: ListView(
            padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 32),
            children: [
              if (value.isEmpty)
                EmptyStateView(
                  icon: Icons.flight_takeoff,
                  title: 'Aucun voyage publié',
                  message: 'Vous partez bientôt ? Proposez vos kilos libres.',
                  actionLabel: 'Proposer mes kilos',
                  onAction: () => context.push(AppRoutes.tripPublish()),
                ),
              for (final m in value) MyTripBlock(key: ValueKey(m.detail.trip.id), myTrip: m),
            ],
          ),
        ),
      AsyncError(:final error) => Center(
          child: ErrorStateView(message: AppException.messageOf(error), onRetry: () => ref.invalidate(myTripsProvider)),
        ),
      _ => const LoadingView(),
    };
  }
}

class _SentList extends ConsumerWidget {
  const _SentList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(myBookingsProvider)) {
      AsyncData(:final value) => RefreshIndicator(
          onRefresh: () => ref.refresh(myBookingsProvider.future),
          child: ListView(
            padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 32),
            children: [
              if (value.isEmpty)
                EmptyStateView(
                  icon: Icons.inventory_2_outlined,
                  title: 'Aucun envoi',
                  message: 'Trouvez un membre qui part et réservez quelques kilos.',
                  actionLabel: 'Chercher un trajet',
                  onAction: () => context.pushReplacement(AppRoutes.voyages),
                ),
              for (final b in value) BookingCard(key: ValueKey(b.id), booking: b),
            ],
          ),
        ),
      AsyncError(:final error) => Center(
          child: ErrorStateView(message: AppException.messageOf(error), onRetry: () => ref.invalidate(myBookingsProvider)),
        ),
      _ => const LoadingView(),
    };
  }
}
