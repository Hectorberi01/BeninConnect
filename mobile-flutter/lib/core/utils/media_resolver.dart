import 'package:beninconnect/core/config/app_config.dart';

/// Source d'une image : fichier de l'API ou image embarquée.
sealed class ResolvedMedia {
  const ResolvedMedia();
}

class NetworkMedia extends ResolvedMedia {
  const NetworkMedia(this.url);
  final String url;
}

class AssetMedia extends ResolvedMedia {
  const AssetMedia(this.assetPath);
  final String assetPath;
}

/// Résout les chemins renvoyés par l'API (« uploads/… », « Posts/post_01.jpg », https).
abstract final class MediaResolver {
  static const _bundledFolders = ['Covers/', 'Events/', 'Posts/', 'Profile/', 'Onboarding/'];

  static ResolvedMedia? resolve(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('uploads/')) {
      return NetworkMedia('${AppConfig.apiUrl.replaceAll(RegExp(r'/+$'), '')}/$path');
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkMedia(path);
    }
    if (_bundledFolders.any(path.startsWith)) {
      return AssetMedia('assets/images/$path');
    }
    return null;
  }
}
