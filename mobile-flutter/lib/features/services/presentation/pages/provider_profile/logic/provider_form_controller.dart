import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/logic/provider_form_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final providerFormControllerProvider =
    NotifierProvider.autoDispose<ProviderFormController, ProviderFormState>(ProviderFormController.new);

/// Assistant du profil prestataire : étapes, photo, choix, enregistrement.
class ProviderFormController extends Notifier<ProviderFormState> {
  @override
  ProviderFormState build() {
    final p = ref.read(myProviderControllerProvider).value;
    if (p == null) return const ProviderFormState();
    return ProviderFormState(
      photoPath: p.profile.photoPath,
      radiusKm: p.profile.serviceRadiusKm,
      atHome: p.profile.servesAtHome,
      premises: p.profile.hasPremises,
      contact: p.profile.contactPreference,
      phonePublic: p.profile.phoneIsPublic,
      legal: p.profile.legalStatus,
      declared: p.qualificationDeclared,
    );
  }

  bool get isLastStep => state.step == ProviderFormRules.steps.length - 1;

  void next() => state = state.copyWith(step: state.step + 1);

  void back() => state = state.copyWith(step: state.step - 1);

  void setRadius(int km) => state = state.copyWith(radiusKm: km);

  void setAtHome(bool value) => state = state.copyWith(atHome: value);

  void setPremises(bool value) => state = state.copyWith(premises: value);

  void setContact(ContactPreference value) => state = state.copyWith(contact: value);

  void setPhonePublic(bool value) => state = state.copyWith(phonePublic: value);

  void setLegal(LegalStatus value) => state = state.copyWith(legal: value);

  void setDeclared(bool value) => state = state.copyWith(declared: value);

  void removePhoto() => state = state.copyWith(photoPath: () => null);

  Future<void> pickPhoto(CaptureSource source) async {
    try {
      final path = await ref.read(pickAndUploadServicePhotoProvider)(
        source,
        onPicked: () => state = state.copyWith(uploadingPhoto: true),
      );
      if (ref.mounted && path != null) state = state.copyWith(photoPath: () => path);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    } finally {
      if (ref.mounted) state = state.copyWith(uploadingPhoto: false);
    }
  }

  Future<ActionOutcome> save(ProviderInput input) async {
    state = state.copyWith(saving: true);
    final outcome = await ref.read(myProviderControllerProvider.notifier).save(input, qualificationDeclared: state.declared);
    if (ref.mounted) state = state.copyWith(saving: false);
    return outcome;
  }
}
