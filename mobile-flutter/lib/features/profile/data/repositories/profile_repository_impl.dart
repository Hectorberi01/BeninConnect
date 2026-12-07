import 'package:beninconnect/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/profile/domain/repositories/profile_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<User> updateProfile(ProfileUpdate update) => _remote.update(update);
}
