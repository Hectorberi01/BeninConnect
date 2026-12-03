import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';

abstract final class AuthSessionModel {
  static AuthSession fromJson(Map<String, Object?> json) => AuthSession(
        token: json['token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, Object?>),
      );
}
