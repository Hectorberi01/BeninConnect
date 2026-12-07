import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class SaveMyProvider {
  const SaveMyProvider(this._r);

  final ServicesRepository _r;

  Future<MyProvider> call(ProviderInput input, {required bool qualificationDeclared}) =>
      _r.saveMyProvider(input, qualificationDeclared: qualificationDeclared);
}
