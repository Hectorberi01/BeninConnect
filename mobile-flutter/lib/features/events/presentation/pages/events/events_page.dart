import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_providers.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_updates_controller.dart';
import 'package:beninconnect/features/events/presentation/pages/events/logic/events_list_controller.dart';
import 'package:beninconnect/features/events/presentation/pages/events/widgets/event_filters_row.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/event_card.dart';
import 'package:beninconnect/shared/widgets/filter_chip_row.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Événements à venir : recherche, catégories, ville, période.
class EventsPage extends ConsumerStatefulWidget {
  const EventsPage({super.key});

  @override
  ConsumerState<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends ConsumerState<EventsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    ref.read(eventsListControllerProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventsListControllerProvider);
    final controller = ref.read(eventsListControllerProvider.notifier);
    final categories = ref.watch(eventCategoriesProvider).value ?? const [];
    final cities = ref.watch(eventCitiesProvider).value ?? const [];
    final events = EventUpdatesController.apply(state.items, ref.watch(eventUpdatesControllerProvider));

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Événements',
              actions: [
                IconButton(
                  tooltip: 'Créer un événement',
                  icon: Icon(Icons.edit_calendar_outlined, color: context.colors.primary),
                  onPressed: () => context.push(AppRoutes.newEventPath),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SearchField(
                controller: _search,
                placeholder: 'Rechercher un événement',
                onChanged: controller.setSearch,
              ),
            ),
            FilterChipRow<String>(
              options: [
                const FilterChipOption(value: null, label: 'Tous'),
                for (final c in categories) FilterChipOption(value: c, label: c),
              ],
              selected: state.filter.category,
              onSelected: controller.setCategory,
            ),
            EventFiltersRow(
              cities: cities,
              city: state.filter.city,
              period: state.filter.period,
              onCity: controller.setCity,
              onPeriod: controller.setPeriod,
            ),
            if (state.status == LoadStatus.ready)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(alignment: Alignment.centerLeft, child: MutedText(state.countLabel)),
              ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(label: 'Chargement des événements…'),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                  ),
                LoadStatus.ready => RefreshIndicator(
                    onRefresh: () async {
                      final error = await controller.load();
                      if (error != null) AppToast.show(error, kind: ToastKind.error);
                    },
                    child: ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
                      children: [
                        if (events.isEmpty)
                          EmptyStateView(
                            icon: Icons.event_busy_outlined,
                            title: 'Aucun événement trouvé',
                            message: 'Modifiez vos filtres pour élargir la recherche.',
                            actionLabel: state.filter.isEmpty ? null : 'Effacer les filtres',
                            onAction: state.filter.isEmpty ? null : _clear,
                          ),
                        for (final event in events) EventCard(key: ValueKey(event.id), event: event),
                      ],
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
