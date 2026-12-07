import 'package:beninconnect/features/services/domain/entities/price_type.dart';

/// Formulaire d'offre.
abstract final class OfferingFormRules {
  static const maxImages = 8;
  static const maxTitle = 100;
  static const maxDescription = 3000;

  /// Envois de photos en parallèle.
  static const parallelUploads = 3;

  static bool isValid({
    required String? categoryId,
    required String title,
    required PriceType priceType,
    required double? amount,
  }) =>
      categoryId != null && title.trim().length >= 3 && (priceType == PriceType.quote || (amount ?? 0) > 0);
}
