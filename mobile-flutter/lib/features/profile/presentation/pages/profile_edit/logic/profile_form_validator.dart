import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_field.dart';

abstract final class ProfileFormValidator {
  /// Erreurs par champ ; formulaire valide si la map est vide.
  static Map<ProfileFormField, String> validate({
    required String firstName,
    required String lastName,
    required String country,
    required String city,
    required String bio,
  }) {
    final errors = <ProfileFormField, String?>{
      ProfileFormField.firstName: FormValidators.length(firstName, 'Le prénom', 2, 40),
      ProfileFormField.lastName: FormValidators.length(lastName, 'Le nom', 2, 40),
      ProfileFormField.country: FormValidators.required(country, 'Le pays'),
      ProfileFormField.city: FormValidators.required(city, 'La ville'),
      ProfileFormField.bio: bio.trim().length > ProfileRules.maxBio
          ? 'La biographie ne doit pas dépasser ${ProfileRules.maxBio} caractères.'
          : null,
    };
    return {
      for (final e in errors.entries)
        if (e.value != null) e.key: e.value!,
    };
  }
}
