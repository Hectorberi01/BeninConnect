import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/profile/di/profile_providers.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/interests_selection.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_edit_state.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_field.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_validator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beninconnect/features/media/domain/entities/photo_frame.dart';

final profileEditControllerProvider =
    NotifierProvider.autoDispose<ProfileEditController, ProfileEditState>(ProfileEditController.new);

/// Modification du profil : photos, centres d'intérêt, enregistrement.
class ProfileEditController extends Notifier<ProfileEditState> {
  @override
  ProfileEditState build() {
    final me = ref.read(sessionControllerProvider).user;
    return ProfileEditState(avatar: me?.avatarImage, cover: me?.coverImage, interests: me?.interests ?? const []);
  }

  void toggleInterest(String interest) {
    final (interests, error) = InterestsSelection.toggle(state.interests, interest);
    final errors = {...state.errors}..remove(ProfileFormField.interests);
    state = state.copyWith(interests: interests, errors: {...errors, ProfileFormField.interests: ?error});
  }

  void showCoverPresets() => state = state.copyWith(showCoverPresets: true);

  void choosePreset(String path) => state = state.copyWith(cover: () => path, showCoverPresets: false);

  void removeImage(ProfileImageKind kind) => state = kind == ProfileImageKind.avatar
      ? state.copyWith(avatar: () => null)
      : state.copyWith(cover: () => null);

  /// Photo de l'appareil, envoyée tout de suite ; renvoie le message d'erreur éventuel.
  Future<String?> importImage(ProfileImageKind kind, CaptureSource source) async {
    final pickAndUpload = ref.read(pickAndUploadPhotoProvider);
    try {
      final frame = kind == ProfileImageKind.avatar ? PhotoFrame.square : PhotoFrame.wide;
      final path = await pickAndUpload(source, frame, onPicked: () => state = state.copyWith(uploading: () => kind));
      if (!ref.mounted) return null;
      state = state.copyWith(uploading: () => null);
      if (path != null) {
        state = kind == ProfileImageKind.avatar ? state.copyWith(avatar: () => path) : state.copyWith(cover: () => path);
      }
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(uploading: () => null);
      return 'Envoi de la photo impossible : ${AppException.messageOf(error)}';
    }
  }

  /// Vrai si le profil est enregistré.
  Future<bool> save({
    required String firstName,
    required String lastName,
    required String profession,
    required String country,
    required String city,
    required String bio,
  }) async {
    if (state.isBusy) return false;
    final errors = ProfileFormValidator.validate(
      firstName: firstName,
      lastName: lastName,
      country: country,
      city: city,
      bio: bio,
    );
    state = state.copyWith(errors: errors, formError: () => null);
    if (errors.isNotEmpty) return false;

    state = state.copyWith(isSaving: true);
    final update = ref.read(updateProfileProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      final user = await update(
        ProfileUpdate(
          firstName: firstName,
          lastName: lastName,
          profession: profession,
          country: country,
          city: city,
          bio: bio,
          interests: state.interests,
          // Chaîne vide : photo retirée.
          avatarImage: state.avatar ?? '',
          coverImage: state.cover ?? '',
        ),
      );
      await session.replaceUser(user);
      return true;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isSaving: false, formError: () => AppException.messageOf(error));
      return false;
    }
  }
}
