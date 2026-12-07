import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_field.dart';

/// État du formulaire « Modifier le profil ». Images déjà envoyées ; null : pas de photo.
class ProfileEditState {
  const ProfileEditState({
    required this.avatar,
    required this.cover,
    required this.interests,
    this.showCoverPresets = false,
    this.uploading,
    this.isSaving = false,
    this.errors = const {},
    this.formError,
  });

  final String? avatar;
  final String? cover;
  final List<String> interests;
  final bool showCoverPresets;
  final ProfileImageKind? uploading;
  final bool isSaving;
  final Map<ProfileFormField, String> errors;
  final String? formError;

  bool get isBusy => isSaving || uploading != null;

  String? errorOf(ProfileFormField field) => errors[field];

  ProfileEditState copyWith({
    String? Function()? avatar,
    String? Function()? cover,
    List<String>? interests,
    bool? showCoverPresets,
    ProfileImageKind? Function()? uploading,
    bool? isSaving,
    Map<ProfileFormField, String>? errors,
    String? Function()? formError,
  }) {
    return ProfileEditState(
      avatar: avatar == null ? this.avatar : avatar(),
      cover: cover == null ? this.cover : cover(),
      interests: interests ?? this.interests,
      showCoverPresets: showCoverPresets ?? this.showCoverPresets,
      uploading: uploading == null ? this.uploading : uploading(),
      isSaving: isSaving ?? this.isSaving,
      errors: errors ?? this.errors,
      formError: formError == null ? this.formError : formError(),
    );
  }
}
