import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';

/// Choix de l'assistant hors champs texte.
class ProviderFormState {
  const ProviderFormState({
    this.step = 0,
    this.photoPath,
    this.uploadingPhoto = false,
    this.radiusKm = 15,
    this.atHome = true,
    this.premises = false,
    this.contact = ContactPreference.inApp,
    this.phonePublic = false,
    this.legal = LegalStatus.individual,
    this.declared = false,
    this.saving = false,
  });

  final int step;
  final String? photoPath;
  final bool uploadingPhoto;
  final int radiusKm;
  final bool atHome;
  final bool premises;
  final ContactPreference contact;
  final bool phonePublic;
  final LegalStatus legal;

  /// Déclaration sur l'honneur (métiers réglementés).
  final bool declared;
  final bool saving;

  ProviderFormState copyWith({
    int? step,
    String? Function()? photoPath,
    bool? uploadingPhoto,
    int? radiusKm,
    bool? atHome,
    bool? premises,
    ContactPreference? contact,
    bool? phonePublic,
    LegalStatus? legal,
    bool? declared,
    bool? saving,
  }) =>
      ProviderFormState(
        step: step ?? this.step,
        photoPath: photoPath == null ? this.photoPath : photoPath(),
        uploadingPhoto: uploadingPhoto ?? this.uploadingPhoto,
        radiusKm: radiusKm ?? this.radiusKm,
        atHome: atHome ?? this.atHome,
        premises: premises ?? this.premises,
        contact: contact ?? this.contact,
        phonePublic: phonePublic ?? this.phonePublic,
        legal: legal ?? this.legal,
        declared: declared ?? this.declared,
        saving: saving ?? this.saving,
      );
}
