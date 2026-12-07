import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/users/data/datasources/users_remote_data_source.dart';
import 'package:beninconnect/features/users/data/repositories/users_repository_impl.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';
import 'package:beninconnect/features/users/domain/usecases/get_user.dart';
import 'package:beninconnect/features/users/domain/usecases/get_users_by_ids.dart';
import 'package:beninconnect/features/users/domain/usecases/search_users.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final usersRemoteDataSourceProvider = Provider<UsersRemoteDataSource>(
  (ref) => UsersRemoteDataSource(ref.watch(apiClientProvider)),
);

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepositoryImpl(ref.watch(usersRemoteDataSourceProvider)),
);

final getUsersByIdsProvider = Provider<GetUsersByIds>(
  (ref) => GetUsersByIds(ref.watch(usersRepositoryProvider)),
);

final searchUsersProvider = Provider((ref) => SearchUsers(ref.watch(usersRepositoryProvider)));

final getUserProvider = Provider((ref) => GetUser(ref.watch(usersRepositoryProvider)));
