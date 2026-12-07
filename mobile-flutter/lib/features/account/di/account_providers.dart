import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/account/data/datasources/account_remote_data_source.dart';
import 'package:beninconnect/features/account/data/repositories/account_repository_impl.dart';
import 'package:beninconnect/features/account/domain/repositories/account_repository.dart';
import 'package:beninconnect/features/account/domain/usecases/delete_account.dart';
import 'package:beninconnect/features/account/domain/usecases/get_privacy.dart';
import 'package:beninconnect/features/account/domain/usecases/update_privacy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepositoryImpl(AccountRemoteDataSource(ref.watch(apiClientProvider))),
);

final getPrivacyProvider = Provider((ref) => GetPrivacy(ref.watch(accountRepositoryProvider)));
final updatePrivacyProvider = Provider((ref) => UpdatePrivacy(ref.watch(accountRepositoryProvider)));
final deleteAccountProvider = Provider((ref) => DeleteAccount(ref.watch(accountRepositoryProvider)));
