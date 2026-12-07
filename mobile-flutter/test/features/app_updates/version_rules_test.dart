import 'dart:math';

import 'package:beninconnect/features/app_updates/domain/entities/app_update_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/version_report.dart';
import 'package:beninconnect/features/app_updates/domain/rules/version_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('comparaison de versions', () {
    expect(VersionRules.compare('1.2.0', '1.1.4'), greaterThan(0));
    expect(VersionRules.compare('1.2', '1.2.0'), 0);
    expect(VersionRules.compare('1.10.0', '1.9.9'), greaterThan(0));
    expect(VersionRules.compare('1.0.0', '1.0.1'), lessThan(0));
  });

  test('envoi au plus toutes les 6 h, sauf changement de compte ou de version', () {
    final now = DateTime(2026, 12, 4, 12);
    final last = VersionReport(at: now.subtract(const Duration(hours: 1)), userId: 'u1', version: '1.2.0');
    expect(VersionRules.shouldReport(null, 'u1', '1.2.0', now: now), isTrue);
    expect(VersionRules.shouldReport(last, 'u1', '1.2.0', now: now), isFalse);
    expect(VersionRules.shouldReport(last, 'u2', '1.2.0', now: now), isTrue);
    expect(VersionRules.shouldReport(last, 'u1', '1.2.1', now: now), isTrue);
    expect(VersionRules.shouldReport(last, 'u1', '1.2.0', now: now.add(const Duration(hours: 6))), isTrue);
  });

  test('ancienne route : bloque seulement sous la version minimale', () {
    expect(VersionRules.legacyStatus('1.1.0', '1.2.0').status, AppUpdateStatus.updateRequired);
    expect(VersionRules.legacyStatus('1.2.0', '1.2.0').status, AppUpdateStatus.unknown);
    expect(VersionRules.legacyStatus('1.2.0', null).forceUpdate, isFalse);
  });

  test('identifiant d’installation au format UUID v4', () {
    final id = VersionRules.newInstallationId(Random(1));
    expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
  });

  test('statut lu depuis l’API', () {
    expect(AppUpdateStatus.fromApi('UPDATE_AVAILABLE'), AppUpdateStatus.updateAvailable);
    expect(AppUpdateStatus.fromApi('autre'), AppUpdateStatus.unknown);
  });
}
