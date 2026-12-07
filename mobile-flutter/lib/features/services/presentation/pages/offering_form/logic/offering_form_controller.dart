import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/offering_input.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/rules/offering_form_rules.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/offering_form/logic/offering_form_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final offeringFormControllerProvider = NotifierProvider.autoDispose
    .family<OfferingFormController, OfferingFormState, String?>(OfferingFormController.new);

/// Offre à créer (offeringId null) ou à modifier : catégorie, prix, photos (3 envois à la fois).
class OfferingFormController extends Notifier<OfferingFormState> {
  OfferingFormController(this.offeringId);

  final String? offeringId;

  /// Offre existante, lue dans mon profil.
  ServiceOffering? get existing =>
      ref.read(myProviderControllerProvider).value?.offerings.where((o) => o.id == offeringId).firstOrNull;

  @override
  OfferingFormState build() {
    final o = existing;
    if (o == null) return const OfferingFormState();
    return OfferingFormState(categoryId: o.categoryId, priceType: o.priceType, images: o.images, active: o.isActive);
  }

  void setCategory(String? id) {
    if (id != null) state = state.copyWith(categoryId: id);
  }

  void setPriceType(PriceType type) => state = state.copyWith(priceType: type);

  void setActive(bool value) => state = state.copyWith(active: value);

  void removeImage(String path) => state = state.copyWith(images: [...state.images.where((p) => p != path)]);

  Future<void> addPhotos() async {
    final free = OfferingFormRules.maxImages - state.images.length - state.uploading;
    if (free <= 0) return;
    state = state.copyWith(preparing: true);
    List<LocalPhoto> photos;
    try {
      photos = await ref.read(pickPhotosProvider)(limit: free);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
      photos = const [];
    }
    if (!ref.mounted) return;
    state = state.copyWith(preparing: false, uploading: state.uploading + photos.length);
    final queue = [...photos];
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final photo = queue.removeAt(0);
        try {
          final path = await ref.read(uploadServiceImageProvider)(photo);
          if (ref.mounted && state.images.length < OfferingFormRules.maxImages) {
            state = state.copyWith(images: [...state.images, path]);
          }
        } catch (error) {
          AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
        } finally {
          if (ref.mounted) state = state.copyWith(uploading: state.uploading - 1);
        }
      }
    }

    await Future.wait([for (var i = 0; i < OfferingFormRules.parallelUploads; i++) worker()]);
  }

  Future<ActionOutcome> save({
    required String title,
    required String description,
    required double? amount,
    required int? durationMinutes,
  }) async {
    final categoryId = state.categoryId;
    if (categoryId == null) return const ActionOutcome.failure('Choisissez une catégorie.');
    state = state.copyWith(saving: true);
    final quote = state.priceType == PriceType.quote;
    final outcome = await ref.read(myProviderControllerProvider.notifier).saveOffering(
          offeringId,
          OfferingInput(
            categoryId: categoryId,
            title: title.trim(),
            description: description.trim().isEmpty ? null : description.trim(),
            priceType: state.priceType,
            priceAmount: quote ? null : amount,
            durationMinutes: durationMinutes,
            images: state.images,
            isActive: state.active,
          ),
        );
    if (ref.mounted) state = state.copyWith(saving: false);
    return outcome;
  }
}
