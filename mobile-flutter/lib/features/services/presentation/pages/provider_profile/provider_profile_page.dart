import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/logic/photo_choice.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/logic/provider_form_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/logic/provider_form_fields.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/widgets/contact_step.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/widgets/presentation_step.dart';
import 'package:beninconnect/shared/widgets/step_progress.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/widgets/zone_step.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Création (assistant en 3 étapes) ou modification du profil prestataire.
class ProviderProfilePage extends ConsumerWidget {
  const ProviderProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myProviderControllerProvider);
    return Scaffold(
      body: ScreenBackground(
        child: switch (mine) {
          AsyncData(:final value) => _ProviderForm(existing: value),
          AsyncError(:final error) => Column(
              children: [
                const ScreenHeader(title: 'Profil prestataire'),
                Expanded(
                  child: Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(myProviderControllerProvider),
                    ),
                  ),
                ),
              ],
            ),
          _ => const Column(children: [ScreenHeader(title: 'Profil prestataire'), Expanded(child: LoadingView())]),
        },
      ),
    );
  }
}

class _ProviderForm extends ConsumerStatefulWidget {
  const _ProviderForm({required this.existing});

  final MyProvider? existing;

  @override
  ConsumerState<_ProviderForm> createState() => _ProviderFormState();
}

class _ProviderFormState extends ConsumerState<_ProviderForm> {
  late final _fields = ProviderFormFields(existing: widget.existing, me: ref.read(currentUserProvider));

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final controller = ref.read(providerFormControllerProvider.notifier);
    final choice = await PhotoChoiceSheet.show(
      context,
      canRemove: ref.read(providerFormControllerProvider).photoPath != null,
    );
    switch (choice) {
      case PickPhoto(:final source):
        await controller.pickPhoto(source);
      case RemovePhoto():
        controller.removePhoto();
      case null:
        break;
    }
  }

  Future<void> _submit() async {
    final input = _fields.toInput(ref.read(providerFormControllerProvider));
    if (input == null) return;
    final outcome = await ref.read(providerFormControllerProvider.notifier).save(input);
    if (!showOutcome(outcome) || !mounted) return;
    final saved = ref.read(myProviderControllerProvider).value;
    // Première fois : enchaîner sur la première offre.
    if (widget.existing == null && (saved?.offerings.isEmpty ?? true)) {
      context.pushReplacement(AppRoutes.offering(first: true));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(providerFormControllerProvider);
    final controller = ref.read(providerFormControllerProvider.notifier);
    const steps = ProviderFormRules.steps;
    final last = controller.isLastStep;
    final editing = widget.existing != null;

    return Column(
      children: [
        ScreenHeader(
          title: editing ? 'Mon profil prestataire' : 'Devenir prestataire',
          subtitle: 'Étape ${state.step + 1} sur ${steps.length} · ${steps[state.step]}',
        ),
        StepProgress(count: steps.length, current: state.step),
        Expanded(
          child: ListenableBuilder(
            listenable: _fields.listenable,
            builder: (context, _) => ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
              children: [
                switch (state.step) {
                  0 => PresentationStep(
                      name: _fields.name,
                      bio: _fields.bio,
                      photoPath: state.photoPath,
                      uploading: state.uploadingPhoto,
                      onPhoto: _choosePhoto,
                    ),
                  1 => ZoneStep(
                      city: _fields.city,
                      country: _fields.country,
                      postalCode: _fields.postalCode,
                      countryCode: _fields.countryCode,
                      cityOutsideList: _fields.cityOutsideList,
                      radiusKm: state.radiusKm,
                      atHome: state.atHome,
                      premises: state.premises,
                      onRadius: controller.setRadius,
                      onAtHome: controller.setAtHome,
                      onPremises: controller.setPremises,
                    ),
                  _ => ContactStep(
                      phone: _fields.phone,
                      siret: _fields.siret,
                      ifu: _fields.ifu,
                      countryCode: _fields.countryCode,
                      contact: state.contact,
                      phonePublic: state.phonePublic,
                      legal: state.legal,
                      declared: state.declared,
                      onContact: controller.setContact,
                      onPhonePublic: controller.setPhonePublic,
                      onLegal: controller.setLegal,
                      onDeclared: controller.setDeclared,
                    ),
                },
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (state.step > 0) ...[
                      Expanded(
                        child: AppButton(label: 'Retour', kind: AppButtonKind.secondary, onPressed: controller.back),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: AppButton(
                        label: last ? (editing ? 'Enregistrer' : 'Continuer vers mon offre') : 'Suivant',
                        icon: last ? Icons.check : Icons.arrow_forward,
                        loading: state.saving,
                        onPressed: !_fields.stepValid(state) || state.uploadingPhoto
                            ? null
                            : (last ? _submit : controller.next),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
