import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

abstract interface class ProfileRepository {
  /// Profil du membre connecté, tel qu'enregistré.
  Future<User> updateProfile(ProfileUpdate update);
}
