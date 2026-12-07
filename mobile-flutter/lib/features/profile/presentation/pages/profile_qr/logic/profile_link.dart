import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Lien public du profil (ouvre l'app, ou la page web du profil).
abstract final class ProfileLink {
  static String of(String userId) => '${AppConfig.siteUrl}/user/$userId';

  static String shareMessage(User user) => '${user.displayName} sur BéninConnect : ${of(user.id)}';
}
