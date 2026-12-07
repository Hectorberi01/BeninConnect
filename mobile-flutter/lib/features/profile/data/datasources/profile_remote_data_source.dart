import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/profile/data/models/profile_update_model.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._api);

  final ApiClient _api;

  Future<User> update(ProfileUpdate update) async => UserModel.fromJson(
        await _api.put('api/users/me', body: ProfileUpdateModel.toJson(update)) as Map<String, Object?>,
      );
}
