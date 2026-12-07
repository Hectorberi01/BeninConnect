import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';

/// Réglages de confidentialité ; settings null tant qu'ils ne sont pas chargés.
class PrivacyState {
  const PrivacyState({this.settings, this.failed = false});

  final PrivacySettings? settings;
  final bool failed;
}
