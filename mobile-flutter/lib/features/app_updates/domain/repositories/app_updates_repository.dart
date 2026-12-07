import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/device_version.dart';

abstract interface class AppUpdatesRepository {
  Future<DeviceVersion> deviceVersion();

  /// Identifiant tiré au premier lancement, gardé dans le trousseau.
  Future<String> installationId();

  /// Envoie la version installée ; le serveur dit si une mise à jour est conseillée ou obligatoire.
  Future<AppVersionStatus> report(String installationId, DeviceVersion device);

  /// Ancienne route : version minimale de la plateforme.
  Future<String?> minimumVersion(String platform);

  /// Version dont le bandeau a été fermé.
  String? dismissedVersion();

  Future<void> dismiss(String version);
}
