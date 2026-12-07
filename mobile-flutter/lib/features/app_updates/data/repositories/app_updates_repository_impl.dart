import 'package:beninconnect/features/app_updates/data/datasources/app_updates_local_data_source.dart';
import 'package:beninconnect/features/app_updates/data/datasources/app_updates_remote_data_source.dart';
import 'package:beninconnect/features/app_updates/data/datasources/device_version_data_source.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/device_version.dart';
import 'package:beninconnect/features/app_updates/domain/repositories/app_updates_repository.dart';

class AppUpdatesRepositoryImpl implements AppUpdatesRepository {
  AppUpdatesRepositoryImpl(this._remote, this._local, this._device);

  final AppUpdatesRemoteDataSource _remote;
  final AppUpdatesLocalDataSource _local;
  final DeviceVersionDataSource _device;

  @override
  Future<DeviceVersion> deviceVersion() => _device.read();

  @override
  Future<String> installationId() => _local.installationId();

  @override
  Future<AppVersionStatus> report(String installationId, DeviceVersion device) => _remote.report(installationId, device);

  @override
  Future<String?> minimumVersion(String platform) => _remote.minimumVersion(platform);

  @override
  String? dismissedVersion() => _local.dismissedVersion();

  @override
  Future<void> dismiss(String version) => _local.dismiss(version);
}
