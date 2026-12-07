import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/profile/data/presets/profile_cover_presets.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_sheet.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_edit_controller.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_field.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/widgets/interests_picker.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/widgets/profile_edit_avatar.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/widgets/profile_edit_cover.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/widgets/profile_edit_header.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/country_city_fields.dart';
import 'package:beninconnect/shared/widgets/cover_presets_grid.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Modification du profil.
class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  late final _me = ref.read(currentUserProvider)!;
  late final _firstName = TextEditingController(text: _me.firstName);
  late final _lastName = TextEditingController(text: _me.lastName);
  late final _profession = TextEditingController(text: _me.profession);
  late final _country = TextEditingController(text: _me.country);
  late final _city = TextEditingController(text: _me.city);
  late final _bio = TextEditingController(text: _me.bio);

  ProfileEditController get _controller => ref.read(profileEditControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Compteur de la biographie et initiales de l'avatar.
    for (final c in [_bio, _firstName, _lastName]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _profession, _country, _city, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _changeImage(ProfileImageKind kind, {required bool hasImage}) async {
    final isCover = kind == ProfileImageKind.cover;
    final action = await ProfileImageSheet.show(
      context,
      kind,
      hasImage: hasImage,
      canView: false,
      withPresets: isCover,
    );
    switch (action) {
      case null || ProfileImageAction.view:
        return;
      case ProfileImageAction.remove:
        _controller.removeImage(kind);
      case ProfileImageAction.presets:
        _controller.showCoverPresets();
      case ProfileImageAction.library || ProfileImageAction.camera:
        final source = action == ProfileImageAction.camera ? CaptureSource.camera : CaptureSource.library;
        final error = await _controller.importImage(kind, source);
        if (error != null) AppToast.show(error, kind: ToastKind.error);
    }
  }

  Future<void> _save() async {
    final saved = await _controller.save(
      firstName: _firstName.text,
      lastName: _lastName.text,
      profession: _profession.text,
      country: _country.text,
      city: _city.text,
      bio: _bio.text,
    );
    if (!saved || !mounted) return;
    AppToast.show('Profil mis à jour.', kind: ToastKind.success);
    context.pop();
  }

  String get _initials {
    String first(String s, String fallback) {
      final name = s.trim().isEmpty ? fallback.trim() : s.trim();
      return name.isEmpty ? '' : name[0];
    }
    return '${first(_firstName.text, _me.firstName)}${first(_lastName.text, _me.lastName)}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileEditControllerProvider);
    final saveAction = state.isBusy ? null : _save;

    return Scaffold(
      body: ScreenBackground(
        child: FormScrollView(
          header: ScreenHeader(
            title: 'Modifier le profil',
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: AppButton(label: 'Enregistrer', small: true, loading: state.isSaving, onPressed: saveAction),
              ),
            ],
          ),
          children: [
            ProfileEditHeader(
              cover: ProfileEditCover(
                cover: state.cover,
                isUploading: state.uploading == ProfileImageKind.cover,
                onEdit: () => _changeImage(ProfileImageKind.cover, hasImage: state.cover != null),
              ),
              avatar: ProfileEditAvatar(
                initials: _initials,
                color: _me.avatarColor,
                image: state.avatar,
                isUploading: state.uploading == ProfileImageKind.avatar,
                onTap: () => _changeImage(ProfileImageKind.avatar, hasImage: state.avatar != null),
              ),
            ),
            if (state.showCoverPresets)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CoverPresetsGrid(
                  paths: ProfileCoverPresets.paths,
                  selected: state.cover,
                  onSelected: _controller.choosePreset,
                ),
              ),
            FormErrorBanner(message: state.formError),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _firstName,
                    label: 'Prénom',
                    error: state.errorOf(ProfileFormField.firstName),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _lastName,
                    label: 'Nom',
                    error: state.errorOf(ProfileFormField.lastName),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),
            AppTextField(
              controller: _profession,
              label: 'Profession',
              placeholder: 'Ingénieure logiciel',
              textCapitalization: TextCapitalization.sentences,
            ),
            CountryCityFields(
              countryController: _country,
              cityController: _city,
              countryError: state.errorOf(ProfileFormField.country),
              cityError: state.errorOf(ProfileFormField.city),
            ),
            AppTextField(
              controller: _bio,
              label: 'Biographie',
              placeholder: 'Parlez de vous, de votre parcours…',
              error: state.errorOf(ProfileFormField.bio),
              hint: '${_bio.text.length} / ${ProfileRules.maxBio}',
              minLines: 3,
              maxLines: 6,
              maxLength: ProfileRules.maxBio,
              textCapitalization: TextCapitalization.sentences,
            ),
            InterestsPicker(
              selected: state.interests,
              error: state.errorOf(ProfileFormField.interests),
              onToggle: _controller.toggleInterest,
            ),
            const SizedBox(height: 24),
            AppButton(label: 'Enregistrer', loading: state.isSaving, onPressed: saveAction),
          ],
        ),
      ),
    );
  }
}
