import 'package:beninconnect/features/services/domain/entities/provider_page.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class SearchProviders {
  const SearchProviders(this._r);

  final ServicesRepository _r;

  Future<ProviderPage> call(ServiceSearchFilter filter, {String? cursor}) => _r.search(filter, cursor: cursor);
}
