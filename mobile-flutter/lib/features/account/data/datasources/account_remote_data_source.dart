import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/account/data/models/privacy_settings_model.dart';
import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';

class AccountRemoteDataSource {
  AccountRemoteDataSource(this._api);

  final ApiClient _api;

  Future<PrivacySettings> getPrivacy() async =>
      PrivacySettingsModel.fromJson(await _api.get('api/users/me/privacy') as Map<String, Object?>);

  Future<PrivacySettings> updatePrivacy(PrivacySettings settings) async => PrivacySettingsModel.fromJson(
        await _api.put('api/users/me/privacy', body: PrivacySettingsModel.toJson(settings)) as Map<String, Object?>,
      );

  Future<void> deleteAccount(String password) => _api.post('api/users/me/delete', body: {'password': password});
}
