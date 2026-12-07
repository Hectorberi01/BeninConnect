import 'package:beninconnect/features/app_updates/domain/entities/app_update_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/device_version.dart';

abstract final class AppVersionStatusModel {
  static AppVersionStatus fromJson(Map<String, Object?> j) => AppVersionStatus(
        currentVersion: j['currentVersion'] as String? ?? '',
        latestVersion: j['latestVersion'] as String?,
        minimumSupportedVersion: j['minimumSupportedVersion'] as String?,
        status: AppUpdateStatus.fromApi(j['status']),
        forceUpdate: j['forceUpdate'] as bool? ?? false,
        storeUrl: j['storeUrl'] as String? ?? '',
      );

  static Map<String, Object?> reportToJson(String installationId, DeviceVersion d) => {
        'installationId': installationId,
        'platform': d.platform,
        'version': d.version,
        'buildNumber': d.buildNumber,
        'osVersion': d.osVersion,
        'pushToken': null,
      };
}
