import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/banners/data/models/home_banner_model.dart';
import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';

class BannersRemoteDataSource {
  BannersRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<HomeBanner>> homeBanners() async => HomeBannerModel.listFromJson(await _api.get('api/banners'));
}
