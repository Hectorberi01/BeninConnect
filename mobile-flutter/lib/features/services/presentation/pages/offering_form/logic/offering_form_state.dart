import 'package:beninconnect/features/services/domain/entities/price_type.dart';

/// Choix du formulaire d'offre hors champs texte.
class OfferingFormState {
  const OfferingFormState({
    this.categoryId,
    this.priceType = PriceType.from,
    this.images = const [],
    this.uploading = 0,
    this.preparing = false,
    this.active = true,
    this.saving = false,
  });

  final String? categoryId;
  final PriceType priceType;

  /// Chemins des photos envoyées.
  final List<String> images;

  /// Photos en cours d'envoi.
  final int uploading;

  /// Sélecteur ouvert (préparation des photos iCloud).
  final bool preparing;
  final bool active;
  final bool saving;

  bool get busy => uploading > 0 || preparing;

  OfferingFormState copyWith({
    String? categoryId,
    PriceType? priceType,
    List<String>? images,
    int? uploading,
    bool? preparing,
    bool? active,
    bool? saving,
  }) =>
      OfferingFormState(
        categoryId: categoryId ?? this.categoryId,
        priceType: priceType ?? this.priceType,
        images: images ?? this.images,
        uploading: uploading ?? this.uploading,
        preparing: preparing ?? this.preparing,
        active: active ?? this.active,
        saving: saving ?? this.saving,
      );
}
