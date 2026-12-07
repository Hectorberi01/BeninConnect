import 'package:beninconnect/features/app_updates/domain/entities/app_update_status.dart';

/// Réponse du serveur sur la version installée.
class AppVersionStatus {
  const AppVersionStatus({
    required this.currentVersion,
    required this.status,
    required this.forceUpdate,
    required this.storeUrl,
    this.latestVersion,
    this.minimumSupportedVersion,
  });

  final String currentVersion;
  final String? latestVersion;
  final String? minimumSupportedVersion;
  final AppUpdateStatus status;
  final bool forceUpdate;

  /// Vide : lien du store par défaut.
  final String storeUrl;

  bool get required => status == AppUpdateStatus.updateRequired;

  bool get available => status == AppUpdateStatus.updateAvailable;
}
