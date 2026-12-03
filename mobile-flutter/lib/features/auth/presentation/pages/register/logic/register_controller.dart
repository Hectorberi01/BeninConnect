import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/di/auth_providers.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_form_validator.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, RegisterState>(RegisterController.new);

/// Inscription : validation puis création du compte (le code arrive par email).
class RegisterController extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState();

  void setTermsAccepted(bool value) => state = state.copyWith(termsAccepted: value);

  /// Vrai si le compte est créé : l'écran passe à la vérification de l'email.
  Future<bool> submit(Registration registration, {required String confirmation}) async {
    if (state.isSubmitting) return false;
    final errors = RegisterFormValidator.validate(
      registration,
      confirmation: confirmation,
      termsAccepted: state.termsAccepted,
    );
    state = state.copyWith(errors: errors);
    if (errors.isNotEmpty) return false;

    state = state.copyWith(isSubmitting: true);
    try {
      await ref.read(registerProvider)(registration);
      return true;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, formError: AppException.messageOf(error));
      }
      return false;
    }
  }
}
