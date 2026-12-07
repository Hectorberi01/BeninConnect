import 'package:beninconnect/features/account/domain/repositories/account_repository.dart';

class DeleteAccount {
  const DeleteAccount(this._repository);

  final AccountRepository _repository;

  Future<void> call(String password) => _repository.deleteAccount(password);
}
