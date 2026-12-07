import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';

abstract interface class AccountRepository {
  Future<PrivacySettings> getPrivacy();

  Future<PrivacySettings> updatePrivacy(PrivacySettings settings);

  /// Suppression définitive (mot de passe exigé).
  Future<void> deleteAccount(String password);
}
