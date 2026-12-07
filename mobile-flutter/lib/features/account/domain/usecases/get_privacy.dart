import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/account/domain/repositories/account_repository.dart';

class GetPrivacy {
  const GetPrivacy(this._repository);

  final AccountRepository _repository;

  Future<PrivacySettings> call() => _repository.getPrivacy();
}
