import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/repositories/app_updates_repository.dart';
import 'package:beninconnect/features/app_updates/domain/rules/version_rules.dart';

/// Envoie la version installée ; si l'API ne répond pas, seule la version minimale compte (jamais de blocage à tort).
class CheckAppVersion {
  const CheckAppVersion(this._r);

  final AppUpdatesRepository _r;

  Future<AppVersionStatus> call() async {
    final device = await _r.deviceVersion();
    try {
      return await _r.report(await _r.installationId(), device);
    } catch (_) {
      return VersionRules.legacyStatus(device.version, await _r.minimumVersion(device.platform));
    }
  }
}
