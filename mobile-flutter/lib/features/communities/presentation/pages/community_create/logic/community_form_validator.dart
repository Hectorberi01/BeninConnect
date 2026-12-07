import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_field.dart';

abstract final class CommunityFormValidator {
  static const maxName = 60;
  static const maxDescription = 500;

  /// Erreurs par champ ; formulaire valide si la map est vide.
  static Map<CommunityFormField, String> validate({
    required String name,
    required String description,
    required String? category,
    required String country,
    required String city,
  }) {
    final errors = <CommunityFormField, String?>{
      CommunityFormField.name: FormValidators.length(name, 'Le nom', 3, maxName),
      CommunityFormField.description: FormValidators.length(description, 'La description', 10, maxDescription),
      CommunityFormField.category: category == null ? 'Choisissez une catégorie.' : null,
      CommunityFormField.country: FormValidators.required(country, 'Le pays'),
      CommunityFormField.city: FormValidators.required(city, 'La ville'),
    };
    return {
      for (final e in errors.entries)
        if (e.value != null) e.key: e.value!,
    };
  }
}
