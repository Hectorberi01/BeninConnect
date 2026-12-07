import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetServiceCategories {
  const GetServiceCategories(this._r);

  final ServicesRepository _r;

  Future<List<ServiceCategory>> call() => _r.getCategories();
}
