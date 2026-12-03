import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Appels HTTP du module membres.
class UsersRemoteDataSource {
  UsersRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<User>> getBatch(List<String> ids) async {
    final json = await _api.post('api/users/batch', body: {'ids': ids}) as List<Object?>;
    return json.cast<Map<String, Object?>>().map(UserModel.fromJson).toList();
  }
}
