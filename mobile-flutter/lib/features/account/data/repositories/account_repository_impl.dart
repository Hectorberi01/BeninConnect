import 'package:beninconnect/features/account/data/datasources/account_remote_data_source.dart';
import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this._remote);

  final AccountRemoteDataSource _remote;

  @override
  Future<PrivacySettings> getPrivacy() => _remote.getPrivacy();

  @override
  Future<PrivacySettings> updatePrivacy(PrivacySettings settings) => _remote.updatePrivacy(settings);

  @override
  Future<void> deleteAccount(String password) => _remote.deleteAccount(password);
}
