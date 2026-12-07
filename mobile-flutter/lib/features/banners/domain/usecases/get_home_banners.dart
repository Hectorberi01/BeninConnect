import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';
import 'package:beninconnect/features/banners/domain/repositories/banners_repository.dart';

class GetHomeBanners {
  const GetHomeBanners(this._r);

  final BannersRepository _r;

  Future<List<HomeBanner>> call() => _r.getHomeBanners();
}
