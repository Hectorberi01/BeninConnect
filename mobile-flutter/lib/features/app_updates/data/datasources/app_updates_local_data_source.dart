import 'package:beninconnect/core/storage/local_key_value_store.dart';
import 'package:beninconnect/core/storage/secure_key_value_store.dart';
import 'package:beninconnect/features/app_updates/domain/rules/version_rules.dart';

/// Identifiant d'installation (trousseau) et version du bandeau fermé.
class AppUpdatesLocalDataSource {
  AppUpdatesLocalDataSource(this._secure, this._local);

  static const _installationKey = 'beninconnect.installationId';
  static const _dismissedKey = 'beninconnect.updateDismissed';

  final SecureKeyValueStore _secure;
  final LocalKeyValueStore _local;

  Future<String> installationId() async {
    final saved = await _secure.read(_installationKey);
    if (saved != null && saved.isNotEmpty) return saved;
    final id = VersionRules.newInstallationId();
    await _secure.write(_installationKey, id);
    return id;
  }

  String? dismissedVersion() => _local.readString(_dismissedKey);

  Future<void> dismiss(String version) => _local.writeString(_dismissedKey, version);
}
