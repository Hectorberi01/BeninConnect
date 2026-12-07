import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/profile/domain/repositories/profile_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class UpdateProfile {
  const UpdateProfile(this._repository);

  final ProfileRepository _repository;

  Future<User> call(ProfileUpdate update) => _repository.updateProfile(update);
}
