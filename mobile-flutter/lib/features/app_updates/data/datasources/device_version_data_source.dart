import 'dart:io';

import 'package:beninconnect/features/app_updates/domain/entities/device_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Version de l'app (package_info_plus) et du système.
class DeviceVersionDataSource {
  Future<DeviceVersion> read() async {
    final info = await PackageInfo.fromPlatform();
    return DeviceVersion(
      platform: Platform.isIOS ? 'ios' : 'android',
      version: info.version,
      buildNumber: info.buildNumber.isEmpty ? null : info.buildNumber,
      osVersion: Platform.operatingSystemVersion,
    );
  }
}
