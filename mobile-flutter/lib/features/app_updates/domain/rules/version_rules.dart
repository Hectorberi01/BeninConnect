import 'dart:math';

import 'package:beninconnect/features/app_updates/domain/entities/app_update_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/version_report.dart';

/// Comparaison de versions et fréquence des envois.
abstract final class VersionRules {
  /// Entre deux envois (sauf changement de compte ou de version).
  static const reportEvery = Duration(hours: 6);

  /// « 1.2.3 » : négatif si a < b.
  static int compare(String a, String b) {
    List<int> parts(String v) => v.split('.').map((n) => int.tryParse(n) ?? 0).toList();
    final pa = parts(a);
    final pb = parts(b);
    for (var i = 0; i < max(pa.length, pb.length); i++) {
      final d = (i < pa.length ? pa[i] : 0) - (i < pb.length ? pb[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }

  /// Au démarrage, après connexion, puis au retour au premier plan au plus toutes les 6 h.
  static bool shouldReport(VersionReport? last, String? userId, String version, {DateTime? now}) =>
      last == null ||
      last.userId != userId ||
      last.version != version ||
      (now ?? DateTime.now()).difference(last.at) >= reportEvery;

  /// Ancienne route (version minimale seulement) : bloque si la version est trop ancienne, sans autre information.
  static AppVersionStatus legacyStatus(String version, String? minimumVersion) {
    final required = minimumVersion != null && minimumVersion.isNotEmpty && compare(version, minimumVersion) < 0;
    return AppVersionStatus(
      currentVersion: version,
      minimumSupportedVersion: minimumVersion,
      status: required ? AppUpdateStatus.updateRequired : AppUpdateStatus.unknown,
      forceUpdate: required,
      storeUrl: '',
    );
  }

  /// Identifiant d'installation (UUID v4) : pas un secret, seulement un repère stable pour ce téléphone.
  static String newInstallationId([Random? random]) {
    final r = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
