import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages/logic/trip_search_controller.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages/widgets/trip_filters_panel.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/trip_card_view.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// « Rechercher un départ » : trajets à venir filtrés par itinéraire, date et type de colis.
class VoyagesPage extends StatelessWidget {
  const VoyagesPage({super.key});

  @override
  Widget build(BuildContext context) => const VoyagesGate(child: _Voyages());
}

class _Voyages extends ConsumerStatefulWidget {
  const _Voyages();

  @override
  ConsumerState<_Voyages> createState() => _VoyagesState();
}

class _VoyagesState extends ConsumerState<_Voyages> {
  static const _loadMoreThreshold = 400.0;
  final _fromCity = TextEditingController();
  final _fromCountry = TextEditingController();
  final _toCity = TextEditingController();
  final _toCountry = TextEditingController();

  List<TextEditingController> get _fields => [_fromCity, _fromCountry, _toCity, _toCountry];

  @override
  void initState() {
    super.initState();
    for (final c in _fields) {
      c.addListener(_onPlaces);
    }
  }

  void _onPlaces() => ref.read(tripSearchControllerProvider.notifier).setPlaces(
        fromCity: _fromCity.text,
        fromCountry: _fromCountry.text,
        toCity: _toCity.text,
        toCountry: _toCountry.text,
      );

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripSearchControllerProvider);
    final controller = ref.read(tripSearchControllerProvider.notifier);
    final info = ref.watch(voyagesInfoProvider).value;
    final canAlert = state.filter.canCreateAlert;

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Rechercher un départ',
              subtitle: 'Des kilos entre membres',
              actions: [
                IconButton(
                  tooltip: 'Mes alertes de trajet',
                  icon: Icon(Icons.notification_add_outlined, color: context.colors.primary),
                  onPressed: () => context.push(AppRoutes.routeAlerts),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final error = await controller.load();
                  if (error != null) AppToast.show(error, kind: ToastKind.error);
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.extentAfter < _loadMoreThreshold) controller.loadMore();
                    return false;
                  },
                  child: ListView.builder(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 32),
                    itemCount: state.items.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TripFiltersPanel(
                              filter: state.filter,
                              fromCity: _fromCity,
                              fromCountry: _fromCountry,
                              toCity: _toCity,
                              toCountry: _toCountry,
                              onBefore: controller.setBefore,
                              onCategory: controller.setCategory,
                            ),
                            if (state.status == LoadStatus.ready)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                child: MutedText('${state.total} trajet(s) à venir'),
                              ),
                          ],
                        );
                      }
                      if (index <= state.items.length) {
                        final t = state.items[index - 1];
                        return TripCardView(key: ValueKey(t.id), trip: t);
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            switch (state.status) {
                              LoadStatus.loading => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                              LoadStatus.failure =>
                                ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                              LoadStatus.ready when state.items.isEmpty => EmptyStateView(
                                  icon: Icons.travel_explore,
                                  title: 'Aucun trajet pour l’instant',
                                  message: canAlert
                                      ? 'Créez une alerte : vous serez prévenu dès qu’un membre publie ce trajet.'
                                      : 'Indiquez le pays de départ et d’arrivée pour créer une alerte.',
                                  actionLabel: canAlert ? 'Créer une alerte' : null,
                                  onAction: canAlert
                                      ? () async {
                                          final outcome = await controller.createAlert();
                                          if (outcome != null) showOutcome(outcome);
                                        }
                                      : null,
                                ),
                              LoadStatus.ready => state.isLoadingMore
                                  ? const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Center(child: CircularProgressIndicator()),
                                    )
                                  : const SizedBox.shrink(),
                            },
                            if (info != null) NoticeBox(icon: Icons.handshake_outlined, text: info.intermediation),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
