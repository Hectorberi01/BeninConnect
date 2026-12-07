import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/account/di/account_providers.dart';
import 'package:beninconnect/features/account/presentation/pages/delete_account/logic/delete_account_state.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deleteAccountControllerProvider =
    NotifierProvider.autoDispose<DeleteAccountController, DeleteAccountState>(DeleteAccountController.new);

/// Suppression définitive du compte, puis déconnexion.
class DeleteAccountController extends Notifier<DeleteAccountState> {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  /// Message affiché sous le champ si le mot de passe manque.
  bool checkPassword(String password) {
    if (password.isNotEmpty) return true;
    state = const DeleteAccountState(error: 'Saisissez votre mot de passe pour confirmer.');
    return false;
  }

  /// Vrai si le compte est supprimé (le routeur ramène à la connexion).
  Future<bool> delete(String password) async {
    if (state.isDeleting) return false;
    state = const DeleteAccountState(isDeleting: true);
    final deleteAccount = ref.read(deleteAccountProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      await deleteAccount(password);
      await session.signOut();
      return true;
    } catch (error) {
      if (ref.mounted) state = DeleteAccountState(error: AppException.messageOf(error));
      return false;
    }
  }
}
