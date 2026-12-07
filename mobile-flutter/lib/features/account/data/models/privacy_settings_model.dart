import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';

abstract final class PrivacySettingsModel {
  static PrivacySettings fromJson(Map<String, Object?> json) => PrivacySettings(
        privateProfile: json['privateProfile'] as bool? ?? false,
        showCity: json['showCity'] as bool? ?? true,
        allowMessages: json['allowMessages'] as bool? ?? true,
      );

  static Map<String, Object?> toJson(PrivacySettings s) => {
        'privateProfile': s.privateProfile,
        'showCity': s.showCity,
        'allowMessages': s.allowMessages,
      };
}
