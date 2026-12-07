import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/logic/provider_form_state.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter/widgets.dart';

/// Champs texte de l'assistant, validation par étape et profil à enregistrer.
class ProviderFormFields {
  ProviderFormFields({MyProvider? existing, User? me})
      : name = TextEditingController(text: existing?.profile.displayName ?? me?.displayName ?? ''),
        bio = TextEditingController(text: existing?.profile.bio ?? ''),
        city = TextEditingController(text: existing?.profile.city ?? me?.city ?? ''),
        country = TextEditingController(
          text: existing == null ? (me?.country ?? '') : Places.countryName(existing.profile.country),
        ),
        postalCode = TextEditingController(text: existing?.profile.postalCode ?? ''),
        phone = TextEditingController(text: existing?.profile.phone ?? ''),
        siret = TextEditingController(text: existing?.profile.siret ?? ''),
        ifu = TextEditingController(text: existing?.profile.ifu ?? '');

  final TextEditingController name;
  final TextEditingController bio;
  final TextEditingController city;
  final TextEditingController country;
  final TextEditingController postalCode;
  final TextEditingController phone;
  final TextEditingController siret;
  final TextEditingController ifu;

  List<TextEditingController> get _all => [name, bio, city, country, postalCode, phone, siret, ifu];

  Listenable get listenable => Listenable.merge(_all);

  String? get countryCode => Places.countryCode(country.text);

  bool get hasCoordinates => city.text.trim().length >= 2 && countryCode != null;

  /// Ville saisie hors liste : la distance se calcule depuis la ville principale du pays.
  bool get cityOutsideList =>
      city.text.trim().isNotEmpty && countryCode != null && Places.matchCity(city.text, country: countryCode) == null;

  bool stepValid(ProviderFormState s) => switch (s.step) {
        0 => ProviderFormRules.presentationValid(name.text),
        1 => ProviderFormRules.zoneValid(hasCoordinates: hasCoordinates, atHome: s.atHome, premises: s.premises),
        _ => ProviderFormRules.contactValid(s.contact, phone.text),
      };

  /// Null si la position est inconnue.
  ProviderInput? toInput(ProviderFormState s) {
    final code = countryCode;
    final coords = code == null ? null : Places.coordinates(city.text.trim(), code);
    if (code == null || coords == null) return null;
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final pro = s.legal != LegalStatus.individual;
    return ProviderInput(
      displayName: name.text.trim(),
      bio: opt(bio),
      photoPath: s.photoPath,
      phone: opt(phone)?.replaceAll(RegExp(r'\s+'), ' '),
      phoneIsPublic: s.phonePublic,
      contactPreference: s.contact,
      legalStatus: s.legal,
      siret: pro && code != 'BJ' ? opt(siret) : null,
      ifu: pro && code == 'BJ' ? opt(ifu) : null,
      country: code,
      city: city.text.trim(),
      postalCode: opt(postalCode),
      latitude: coords.lat,
      longitude: coords.lng,
      serviceRadiusKm: s.radiusKm,
      servesAtHome: s.atHome,
      hasPremises: s.premises,
    );
  }

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}
