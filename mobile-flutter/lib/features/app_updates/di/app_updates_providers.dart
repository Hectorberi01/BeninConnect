import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/core/storage/storage_providers.dart';
import 'package:beninconnect/features/app_updates/data/datasources/app_updates_local_data_source.dart';
import 'package:beninconnect/features/app_updates/data/datasources/app_updates_remote_data_source.dart';
import 'package:beninconnect/features/app_updates/data/datasources/device_version_data_source.dart';
import 'package:beninconnect/features/app_updates/data/repositories/app_updates_repository_impl.dart';
import 'package:beninconnect/features/app_updates/domain/repositories/app_updates_repository.dart';
import 'package:beninconnect/features/app_updates/domain/usecases/check_app_version.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appUpdatesRepositoryProvider = Provider<AppUpdatesRepository>(
  (ref) => AppUpdatesRepositoryImpl(
    AppUpdatesRemoteDataSource(ref.watch(apiClientProvider)),
    AppUpdatesLocalDataSource(ref.watch(secureKeyValueStoreProvider), ref.watch(localKeyValueStoreProvider)),
    DeviceVersionDataSource(),
  ),
);

final checkAppVersionProvider = Provider((ref) => CheckAppVersion(ref.watch(appUpdatesRepositoryProvider)));
