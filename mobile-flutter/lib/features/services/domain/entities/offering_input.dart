import 'package:beninconnect/features/services/domain/entities/price_type.dart';

/// Offre saisie par le prestataire.
class OfferingInput {
  const OfferingInput({
    required this.categoryId,
    required this.title,
    required this.priceType,
    required this.images,
    required this.isActive,
    this.description,
    this.priceAmount,
    this.durationMinutes,
  });

  final String categoryId;
  final String title;
  final String? description;
  final PriceType priceType;

  /// Null pour « Sur devis ».
  final double? priceAmount;
  final int? durationMinutes;
  final List<String> images;
  final bool isActive;
}
