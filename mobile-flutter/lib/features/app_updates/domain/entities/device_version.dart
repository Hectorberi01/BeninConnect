/// Version de l'application et du système du téléphone.
class DeviceVersion {
  const DeviceVersion({required this.platform, required this.version, this.buildNumber, this.osVersion});

  /// « ios » ou « android ».
  final String platform;
  final String version;
  final String? buildNumber;
  final String? osVersion;
}
