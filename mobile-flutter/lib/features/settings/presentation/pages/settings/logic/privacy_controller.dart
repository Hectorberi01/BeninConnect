import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/account/di/account_providers.dart';
import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/logic/privacy_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final privacyControllerProvider =
    NotifierProvider.autoDispose<PrivacyController, PrivacyState>(PrivacyController.new);

/// Confidentialité lue et enregistrée sur le serveur.
class PrivacyController extends Notifier<PrivacyState> {
  @override
  PrivacyState build() {
    Future.microtask(_load);
    return const PrivacyState();
  }

  Future<void> _load() async {
    try {
      final settings = await ref.read(getPrivacyProvider)();
      if (ref.mounted) state = PrivacyState(settings: settings);
    } catch (_) {
      if (ref.mounted) state = const PrivacyState(failed: true);
    }
  }

  /// Mise à jour immédiate, annulée si l'API refuse ; renvoie le message d'erreur éventuel.
  Future<String?> change(PrivacySettings Function(PrivacySettings current) edit) async {
    final previous = state.settings;
    if (previous == null) return null;
    final updatePrivacy = ref.read(updatePrivacyProvider);
    state = PrivacyState(settings: edit(previous));
    try {
      final saved = await updatePrivacy(state.settings!);
      if (ref.mounted) state = PrivacyState(settings: saved);
      return null;
    } catch (error) {
      if (ref.mounted) state = PrivacyState(settings: previous);
      return AppException.messageOf(error);
    }
  }
}
