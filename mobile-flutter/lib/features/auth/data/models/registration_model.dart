import 'package:beninconnect/features/auth/domain/entities/registration.dart';

abstract final class RegistrationModel {
  static Map<String, Object?> toJson(Registration r) => {
        'firstName': r.firstName.trim(),
        'lastName': r.lastName.trim(),
        'email': r.email.trim(),
        'country': r.country.trim(),
        'city': r.city.trim(),
        'password': r.password,
      };
}
