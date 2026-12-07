/// Catégorie de services (deux niveaux : parent et sous-catégories).
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.parentId,
    this.requiresQualification = false,
    this.activeProviders = 0,
    this.children = const [],
  });

  final String id;
  final String name;

  /// Nom d'icône Material Community (« hair-dryer »).
  final String icon;
  final String? parentId;

  /// Métier réglementé (diplôme ou autorisation exigés).
  final bool requiresQualification;
  final int activeProviders;
  final List<ServiceCategory> children;
}
