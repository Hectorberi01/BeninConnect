import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/di/auth_providers.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/logic/login_form_validator.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/logic/login_state.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, LoginState>(LoginController.new);

/// Connexion : validation, appel à l'API, ouverture de la session.
class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() =>
      LoginState(rememberMe: ref.read(preferencesControllerProvider).rememberMe);

  void setRememberMe(bool value) => state = state.copyWith(rememberMe: value);

  Future<void> submit({required String email, required String password}) async {
    if (state.isSubmitting) return;
    final errors = LoginFormValidator.validate(email: email, password: password);
    if (errors.hasErrors) {
      state = state.copyWith(fieldErrors: errors);
      return;
    }
    state = state.copyWith(isSubmitting: true, fieldErrors: const LoginFieldErrors());

    final remember = state.rememberMe;
    final login = ref.read(loginProvider);
    final preferences = ref.read(preferencesControllerProvider.notifier);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      final result = await login(email: email, password: password);
      await preferences.setRememberMe(remember);
      // Le routeur redirige vers l'accueil.
      await session.start(result, remember: remember);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, formError: AppException.messageOf(error));
      }
    }
  }
}
