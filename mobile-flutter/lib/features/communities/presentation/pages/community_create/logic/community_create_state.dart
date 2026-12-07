import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_field.dart';

/// État de la création de communauté.
class CommunityCreateState {
  const CommunityCreateState({
    required this.cover,
    this.category,
    this.visibility = CommunityVisibility.public,
    this.isUploadingCover = false,
    this.isSubmitting = false,
    this.errors = const {},
    this.formError,
  });

  /// Couverture proposée (Covers/…) ou photo envoyée (uploads/…).
  final String? cover;
  final String? category;
  final CommunityVisibility visibility;
  final bool isUploadingCover;
  final bool isSubmitting;
  final Map<CommunityFormField, String> errors;
  final String? formError;

  String? errorOf(CommunityFormField field) => errors[field];

  CommunityCreateState copyWith({
    String? cover,
    String? category,
    CommunityVisibility? visibility,
    bool? isUploadingCover,
    bool? isSubmitting,
    Map<CommunityFormField, String>? errors,
    String? formError,
  }) {
    return CommunityCreateState(
      cover: cover ?? this.cover,
      category: category ?? this.category,
      visibility: visibility ?? this.visibility,
      isUploadingCover: isUploadingCover ?? this.isUploadingCover,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errors: errors ?? this.errors,
      formError: formError,
    );
  }
}
