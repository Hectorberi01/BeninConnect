import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/communities/data/presets/cover_presets.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/communities/domain/entities/new_community.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_create_state.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_validator.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

final communityCreateControllerProvider =
    NotifierProvider.autoDispose<CommunityCreateController, CommunityCreateState>(CommunityCreateController.new);

/// Création d'une communauté : couverture, catégorie, confidentialité, envoi.
class CommunityCreateController extends Notifier<CommunityCreateState> {
  @override
  CommunityCreateState build() => CommunityCreateState(cover: CoverPresets.paths.firstOrNull);

  void setCategory(String category) => state = state.copyWith(category: category);

  void setVisibility(CommunityVisibility visibility) => state = state.copyWith(visibility: visibility);

  void choosePreset(String path) => state = state.copyWith(cover: path);

  /// Photo de l'appareil, envoyée tout de suite ; renvoie le message d'erreur éventuel.
  Future<String?> importCover(CaptureSource source) async {
    final pickPhoto = ref.read(pickFramedPhotoProvider);
    final upload = ref.read(uploadImageProvider);
    try {
      final photo = await pickPhoto(source, PhotoFrame.wide);
      if (photo == null || !ref.mounted) return null;
      state = state.copyWith(isUploadingCover: true);
      final path = await upload(photo);
      if (ref.mounted) state = state.copyWith(cover: path, isUploadingCover: false);
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isUploadingCover: false);
      return 'Envoi de la photo impossible : ${AppException.messageOf(error)}';
    }
  }

  /// Communauté créée, ou null si le formulaire est invalide ou refusé.
  Future<Community?> submit({
    required String name,
    required String description,
    required String country,
    required String city,
  }) async {
    if (state.isSubmitting || state.isUploadingCover) return null;
    final errors = CommunityFormValidator.validate(
      name: name,
      description: description,
      category: state.category,
      country: country,
      city: city,
    );
    state = state.copyWith(errors: errors);
    if (errors.isNotEmpty) return null;

    state = state.copyWith(isSubmitting: true);
    final create = ref.read(createCommunityProvider);
    final communities = ref.read(communitiesControllerProvider.notifier);
    try {
      final community = await create(
        NewCommunity(
          name: name.trim(),
          description: description.trim(),
          category: state.category!,
          country: country.trim(),
          city: city.trim(),
          visibility: state.visibility,
          coverImage: state.cover,
        ),
      );
      communities.addCreated(community);
      return community;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isSubmitting: false, formError: AppException.messageOf(error));
      return null;
    }
  }
}
