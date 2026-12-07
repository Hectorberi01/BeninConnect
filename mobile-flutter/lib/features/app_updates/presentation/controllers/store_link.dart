import 'dart:io';

import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/utils/external_links.dart';

/// Ouvre la fiche du store (celle du serveur, sinon celle de la plateforme).
abstract final class StoreLink {
  static Future<void> open(String serverUrl) => ExternalLinks.openStore(
        serverUrl.isNotEmpty ? serverUrl : (Platform.isIOS ? AppConfig.iosStoreUrl : AppConfig.androidStoreUrl),
      );
}
