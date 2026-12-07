import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/app_updates/data/models/app_version_status_model.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/domain/entities/device_version.dart';

class AppUpdatesRemoteDataSource {
  AppUpdatesRemoteDataSource(this._api);

  final ApiClient _api;

  Future<AppVersionStatus> report(String installationId, DeviceVersion device) async => AppVersionStatusModel.fromJson(
        await _api.post('api/app/installations', body: AppVersionStatusModel.reportToJson(installationId, device))
            as Map<String, Object?>,
      );

  Future<String?> minimumVersion(String platform) async =>
      (await _api.get('api/app/version', query: {'platform': platform}) as Map<String, Object?>)['minimumVersion']
          as String?;
}
