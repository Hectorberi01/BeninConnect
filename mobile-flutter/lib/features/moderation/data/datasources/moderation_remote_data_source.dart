import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Appels HTTP de signalement et de blocage.
class ModerationRemoteDataSource {
  ModerationRemoteDataSource(this._api);

  final ApiClient _api;

  Future<void> report(String targetType, String targetId, String reason) => _api.post(
        'api/reports',
        body: {'targetType': targetType, 'targetId': targetId, 'reason': reason, 'details': null},
      );

  Future<void> block(String userId) => _api.post('api/users/$userId/block');

  Future<void> unblock(String userId) => _api.delete('api/users/$userId/block');

  Future<List<User>> getBlocked() async => (await _api.get('api/users/me/blocked') as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(UserModel.fromJson)
      .toList();
}
