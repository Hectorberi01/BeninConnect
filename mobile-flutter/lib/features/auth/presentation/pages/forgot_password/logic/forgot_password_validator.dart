import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';

abstract final class ForgotPasswordValidator {
  static Map<ForgotPasswordField, String> validateEmail(String email) {
    final error = FormValidators.email(email);
    return error == null ? const {} : {ForgotPasswordField.email: error};
  }

  static Map<ForgotPasswordField, String> validateReset({
    required String code,
    required String password,
    required String confirmation,
  }) {
    final errors = <ForgotPasswordField, String?>{
      ForgotPasswordField.code: FormValidators.verificationCode(code),
      ForgotPasswordField.password: FormValidators.password(password),
      ForgotPasswordField.confirmation: FormValidators.confirmation(password, confirmation),
    };
    return {
      for (final entry in errors.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }
}
