import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';

/// Offre d'un prestataire (portfolio de photos).
class ServiceOffering {
  const ServiceOffering({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.description,
    required this.priceType,
    required this.currency,
    required this.images,
    required this.isActive,
    required this.hiddenReason,
    this.requiresQualification = false,
    this.priceAmount,
    this.durationMinutes,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final bool requiresQualification;
  final String title;
  final String description;
  final PriceType priceType;
  final double? priceAmount;

  /// « EUR » ou « XOF ».
  final String currency;
  final int? durationMinutes;
  final List<String> images;
  final bool isActive;
  final ServiceHiddenReason hiddenReason;
}
