import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';

abstract interface class BannersRepository {
  /// Bannières en ligne, dans l'ordre de la console.
  Future<List<HomeBanner>> getHomeBanners();
}
