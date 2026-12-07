import 'package:beninconnect/features/services/data/models/service_json.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/entities/services_info.dart';

/// Catégories et textes d'information.
abstract final class ServiceCatalogModel {
  static ServiceCategory category(Map<String, Object?> j) => ServiceCategory(
        id: j.str('id'),
        name: j.str('name'),
        icon: j.str('icon'),
        parentId: j.optStr('parentId'),
        requiresQualification: j.flag('requiresQualification'),
        activeProviders: j.integer('activeProviders'),
        children: j.maps('children').map(category).toList(),
      );

  static List<ServiceCategory> categories(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(category).toList();

  static ServicesInfo info(Map<String, Object?> j) => ServicesInfo(
        intermediation: j.str('intermediation'),
        qualifications: j.str('qualifications'),
        reviews: j.str('reviews'),
        taxNotice: j.str('taxNotice'),
        taxLinks: [for (final l in j.maps('taxLinks')) (label: l.str('label'), url: l.str('url'))],
      );
}
