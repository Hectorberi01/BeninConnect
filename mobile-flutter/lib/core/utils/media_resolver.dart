import 'package:beninconnect/core/network/api_endpoint.dart';

/// Source d'une image : fichier de l'API ou image embarquée.
sealed class ResolvedMedia {
  const ResolvedMedia();
}

class NetworkMedia extends ResolvedMedia {
  const NetworkMedia(this.url);
  final String url;
}

/// Fichier de l'appareil (photo choisie, pas encore envoyée).
class FileMedia extends ResolvedMedia {
  const FileMedia(this.filePath);
  final String filePath;
}

class AssetMedia extends ResolvedMedia {
  const AssetMedia(this.assetPath);
  final String assetPath;
}

/// Résout les chemins renvoyés par l'API (« uploads/… », « Posts/post_01.jpg », https).
abstract final class MediaResolver {
  static const _bundledFolders = ['Covers/', 'Events/', 'Posts/', 'Profile/', 'Onboarding/', 'Create/'];

  static ResolvedMedia? resolve(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('uploads/')) {
      return NetworkMedia('${ApiEndpoint.instance.baseUrl.replaceAll(RegExp(r'/+$'), '')}/$path');
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkMedia(path);
    }
    if (path.startsWith('/')) return FileMedia(path);
    if (path.startsWith('file://')) return FileMedia(Uri.parse(path).toFilePath());
    if (_bundledFolders.any(path.startsWith)) {
      return AssetMedia('assets/images/$path');
    }
    return null;
  }
}
