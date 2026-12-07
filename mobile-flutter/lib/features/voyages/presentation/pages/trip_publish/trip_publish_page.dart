import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/logic/trip_form_controller.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/logic/trip_form_fields.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/widgets/conditions_step.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/widgets/route_step.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/step_progress.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Publier (tripId null) ou modifier un trajet, en deux étapes.
class TripPublishPage extends ConsumerWidget {
  const TripPublishPage({super.key, this.tripId});

  final String? tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = tripId;
    final Widget body;
    if (id == null) {
      body = const _TripForm(tripId: null, existing: null);
    } else {
      body = switch (ref.watch(tripProvider(id))) {
        AsyncData(:final value) => _TripForm(tripId: id, existing: value),
        AsyncError(:final error) => Column(
            children: [
              const ScreenHeader(title: 'Modifier mon trajet'),
              Expanded(
                child: Center(
                  child: ErrorStateView(
                    message: AppException.messageOf(error),
                    onRetry: () => ref.invalidate(tripProvider(id)),
                  ),
                ),
              ),
            ],
          ),
        _ => const Column(children: [ScreenHeader(title: 'Modifier mon trajet'), Expanded(child: LoadingView())]),
      };
    }
    return VoyagesGate(child: Scaffold(body: ScreenBackground(child: body)));
  }
}

class _TripForm extends ConsumerStatefulWidget {
  const _TripForm({required this.tripId, required this.existing});

  final String? tripId;
  final TripDetail? existing;

  @override
  ConsumerState<_TripForm> createState() => _TripFormState();
}

class _TripFormState extends ConsumerState<_TripForm> {
  late final _fields = TripFormFields(existing: widget.existing);

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = tripFormControllerProvider(widget.tripId);
    final input = _fields.toInput(ref.read(provider));
    if (input == null) return;
    final result = await ref.read(provider.notifier).save(input);
    if (!mounted) return;
    if (result.error case final error?) {
      AppToast.show(error, kind: ToastKind.error);
      return;
    }
    AppToast.show(
      widget.tripId == null ? 'Trajet publié : les membres intéressés sont prévenus.' : 'Trajet modifié.',
      kind: ToastKind.success,
    );
    context.pushReplacement(AppRoutes.trip(result.tripId!));
  }

  @override
  Widget build(BuildContext context) {
    final provider = tripFormControllerProvider(widget.tripId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final info = ref.watch(voyagesInfoProvider).value;
    final editing = widget.tripId != null;

    return Column(
      children: [
        ScreenHeader(
          title: editing ? 'Modifier mon trajet' : 'Proposer mes kilos',
          subtitle: 'Étape ${state.step + 1} sur 2',
          onBack: state.step == 1 ? controller.back : null,
        ),
        StepProgress(count: 2, current: state.step),
        Expanded(
          child: ListenableBuilder(
            listenable: _fields.listenable,
            builder: (context, _) {
              final routeValid = _fields.routeValid(state, info);
              return ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
                children: [
                  if (state.step == 0) ...[
                    RouteStep(
                      fromCity: _fields.fromCity,
                      fromCountry: _fields.fromCountry,
                      toCity: _fields.toCity,
                      toCountry: _fields.toCountry,
                      capacity: _fields.capacity,
                      date: state.departureDate,
                      maxDays: info?.maxDaysAhead ?? 90,
                      sameCity: _fields.sameCity,
                      dateError: _fields.dateError(state, info),
                      capacityError: _fields.capacityError(info),
                      onDate: controller.setDate,
                    ),
                    AppButton(
                      label: 'Continuer',
                      icon: Icons.arrow_forward,
                      onPressed: routeValid ? controller.next : null,
                    ),
                  ] else ...[
                    ConditionsStep(
                      price: _fields.price,
                      zones: _fields.zones,
                      notes: _fields.notes,
                      categories: state.categories,
                      currency: state.currency,
                      rulesAccepted: state.rulesAccepted,
                      info: info,
                      onCategories: controller.setCategories,
                      onCurrency: controller.setCurrency,
                      onRules: controller.setRules,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: editing ? 'Enregistrer' : 'Publier le trajet',
                      icon: Icons.check,
                      loading: state.saving,
                      onPressed: routeValid && _fields.conditionsValid(state) ? _submit : null,
                    ),
                    const SizedBox(height: 12),
                    const MutedText(
                      'Le prix est indicatif : aucun paiement ne passe par BéninConnect.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
