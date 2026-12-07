import 'package:beninconnect/features/banners/data/datasources/banners_remote_data_source.dart';
import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';
import 'package:beninconnect/features/banners/domain/repositories/banners_repository.dart';

class BannersRepositoryImpl implements BannersRepository {
  BannersRepositoryImpl(this._remote);

  final BannersRemoteDataSource _remote;

  @override
  Future<List<HomeBanner>> getHomeBanners() => _remote.homeBanners();
}
