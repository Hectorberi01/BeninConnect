import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';

/// Assistant du profil prestataire (3 étapes).
abstract final class ProviderFormRules {
  static const steps = ['Présentation', 'Zone', 'Contact et statut'];
  static const radii = [5, 10, 15, 25, 50, 100];
  static const maxName = 80;
  static const maxBio = 1500;

  static bool presentationValid(String name) => name.trim().length >= 2;

  /// Position connue et au moins un mode d'intervention.
  static bool zoneValid({required bool hasCoordinates, required bool atHome, required bool premises}) =>
      hasCoordinates && (atHome || premises);

  /// Téléphone obligatoire (8 chiffres au moins) hors messagerie.
  static bool contactValid(ContactPreference contact, String phone) =>
      contact == ContactPreference.inApp || phone.replaceAll(RegExp(r'\D'), '').length >= 8;

  /// Retire les caractères invisibles des numéros collés (espaces insécables, marques de direction).
  static String cleanPhone(String text) =>
      text.replaceAll(RegExp('[   ]'), ' ').replaceAll(RegExp(r'[^\d+ .\-()]'), '');
}
