import 'package:beninconnect/features/app_updates/di/app_updates_providers.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/version_report.dart';
import 'package:beninconnect/features/app_updates/domain/rules/version_rules.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appVersionControllerProvider =
    NotifierProvider<AppVersionController, AppVersionStatus?>(AppVersionController.new);

/// Statut de la version installée : envoyé au démarrage, après connexion et au retour dans l'app (6 h au plus).
class AppVersionController extends Notifier<AppVersionStatus?> {
  VersionReport? _last;
  String? _version;

  @override
  AppVersionStatus? build() {
    final lifecycle = AppLifecycleListener(onResume: check);
    ref
      ..onDispose(lifecycle.dispose)
      ..listen(currentUserProvider.select((u) => u?.id), (_, _) => check());
    Future.microtask(check);
    return null;
  }

  Future<void> check() async {
    final userId = ref.read(currentUserProvider)?.id;
    try {
      final version = _version ??= (await ref.read(appUpdatesRepositoryProvider).deviceVersion()).version;
      if (!VersionRules.shouldReport(_last, userId, version)) return;
      _last = VersionReport(at: DateTime.now(), userId: userId, version: version);
      final status = await ref.read(checkAppVersionProvider)();
      if (ref.mounted) state = status;
    } catch (_) {
      // Injoignable : nouvel essai au prochain retour dans l'app.
      _last = null;
    }
  }
}
