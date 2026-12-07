import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/rules/booking_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_form_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_book/logic/booking_sender.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_checkbox.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/parcel_category_chips.dart';
import 'package:beninconnect/shared/widgets/prohibited_notice.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/trip_route.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Demande de réservation : poids, type de colis, contenu, attestation.
class TripBookPage extends ConsumerWidget {
  const TripBookPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider(tripId));
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              const ScreenHeader(title: 'Réserver des kilos'),
              Expanded(
                child: switch (trip) {
                  AsyncData(:final value) => _BookingForm(detail: value),
                  AsyncError(:final error) => Center(
                      child: ErrorStateView(
                        message: AppException.messageOf(error),
                        onRetry: () => ref.invalidate(tripProvider(tripId)),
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

class _BookingForm extends ConsumerStatefulWidget {
  const _BookingForm({required this.detail});

  final TripDetail detail;

  @override
  ConsumerState<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<_BookingForm> {
  final _weight = TextEditingController();
  final _description = TextEditingController();
  ParcelCategory? _category;
  var _certified = false;
  var _sending = false;

  @override
  void dispose() {
    _weight.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _send(double weight) async {
    setState(() => _sending = true);
    final sent = await BookingSender.send(
      ref,
      widget.detail.trip.id,
      BookingInput(weightKg: weight, category: _category!, description: _description.text.trim(), certified: _certified),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) context.pushReplacement(AppRoutes.voyagesMine(sent: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.detail.trip;
    final info = ref.watch(voyagesInfoProvider).value;
    final min = info?.minBookingKg ?? 0.5;
    final max = BookingRules.maxWeight(t.remainingKg, info?.maxBookingKg ?? 50);
    return ListenableBuilder(
      listenable: Listenable.merge([_weight, _description]),
      builder: (context, _) {
        final weight = TripFormRules.parseNumber(_weight.text);
        final weightError = _weight.text.trim().isEmpty ? null : BookingRules.weightError(weight ?? -1, min: min, max: max);
        final valid = (weight ?? 0) > 0 &&
            weightError == null &&
            _category != null &&
            BookingRules.descriptionValid(_description.text) &&
            _certified;
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
          children: [
            TripRoute(fromCity: t.fromCity, toCity: t.toCity, big: true),
            const SizedBox(height: 2),
            MutedText(
              '${TripDay.format(t.departureDate, withYear: true)} · ${t.traveler.name} · '
              '${VoyageTexts.kg(t.remainingKg)} disponibles',
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _weight,
              label: 'Poids (kg)',
              placeholder: 'Ex. 3',
              error: weightError,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
            ),
            Text('Type de colis', style: AppTextStyles.label.copyWith(color: context.colors.text)),
            const SizedBox(height: 8),
            ParcelCategoryChips(
              allowed: t.acceptedCategories,
              selected: [?_category],
              onChanged: (value) => setState(() => _category = value.lastOrNull),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _description,
              label: 'Contenu du colis',
              placeholder: 'Ex. vêtements pour enfants, deux paires de chaussures',
              hint: 'Décrivez précisément : le voyageur vérifiera le contenu.',
              minLines: 3,
              maxLines: 6,
              maxLength: BookingRules.maxDescription,
              textCapitalization: TextCapitalization.sentences,
            ),
            if (info != null) ProhibitedNotice(items: info.prohibitedItems),
            const NoticeBox(
              icon: Icons.inventory_2_outlined,
              text: 'Le colis est remis ouvert au voyageur, qui vérifie son contenu. Une fois la réservation acceptée, '
                  'vous recevrez un code à transmettre à votre destinataire.',
            ),
            const SizedBox(height: 12),
            AppCheckbox(
              checked: _certified,
              onChanged: (value) => setState(() => _certified = value),
              label: 'Je certifie que le contenu ne contient aucun objet interdit.',
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Envoyer la demande',
              icon: Icons.send,
              loading: _sending,
              onPressed: valid ? () => _send(weight!) : null,
            ),
            const SizedBox(height: 12),
            const MutedText(
              'Aucun paiement dans l’application : le prix se règle entre vous.',
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
