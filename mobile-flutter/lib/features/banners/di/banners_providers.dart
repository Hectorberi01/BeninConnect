import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/banners/data/datasources/banners_remote_data_source.dart';
import 'package:beninconnect/features/banners/data/repositories/banners_repository_impl.dart';
import 'package:beninconnect/features/banners/domain/repositories/banners_repository.dart';
import 'package:beninconnect/features/banners/domain/usecases/get_home_banners.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bannersRepositoryProvider = Provider<BannersRepository>(
  (ref) => BannersRepositoryImpl(BannersRemoteDataSource(ref.watch(apiClientProvider))),
);

final getHomeBannersProvider = Provider((ref) => GetHomeBanners(ref.watch(bannersRepositoryProvider)));
