import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_field.dart';

abstract final class RegisterFormValidator {
  /// Erreurs par champ ; formulaire valide si la map est vide.
  static Map<RegisterField, String> validate(
    Registration r, {
    required String confirmation,
    required bool termsAccepted,
  }) {
    final errors = <RegisterField, String?>{
      RegisterField.firstName: FormValidators.length(r.firstName, 'Le prénom', 2, 40),
      RegisterField.lastName: FormValidators.length(r.lastName, 'Le nom', 2, 40),
      RegisterField.email: FormValidators.email(r.email),
      RegisterField.country: FormValidators.required(r.country, 'Le pays'),
      RegisterField.city: FormValidators.required(r.city, 'La ville'),
      RegisterField.password: FormValidators.password(r.password),
      RegisterField.confirmation: FormValidators.confirmation(r.password, confirmation),
      RegisterField.terms:
          termsAccepted ? null : "Vous devez accepter les conditions d'utilisation.",
    };
    return {
      for (final entry in errors.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }
}
