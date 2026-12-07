import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:beninconnect/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:beninconnect/features/profile/domain/repositories/profile_repository.dart';
import 'package:beninconnect/features/profile/domain/usecases/update_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ProfileRemoteDataSource(ref.watch(apiClientProvider))),
);

final updateProfileProvider = Provider((ref) => UpdateProfile(ref.watch(profileRepositoryProvider)));
