import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Appels HTTP du module membres.
class UsersRemoteDataSource {
  UsersRemoteDataSource(this._api);

  final ApiClient _api;

  Future<User> getUser(String id) async => UserModel.fromJson(await _api.get('api/users/$id') as Map<String, Object?>);

  Future<List<User>> search(String query) async =>
      (await _api.get('api/users', query: {'search': query}) as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(UserModel.fromJson)
          .toList();

  Future<List<User>> getBatch(List<String> ids) async {
    final json = await _api.post('api/users/batch', body: {'ids': ids}) as List<Object?>;
    return json.cast<Map<String, Object?>>().map(UserModel.fromJson).toList();
  }
}
