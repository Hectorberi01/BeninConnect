import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/account/domain/repositories/account_repository.dart';

class UpdatePrivacy {
  const UpdatePrivacy(this._repository);

  final AccountRepository _repository;

  Future<PrivacySettings> call(PrivacySettings settings) => _repository.updatePrivacy(settings);
}
