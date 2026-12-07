import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/data/presets/cover_presets.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_create_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_field.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_validator.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/widgets/community_cover_picker.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/widgets/community_visibility_selector.dart';
import 'package:beninconnect/shared/widgets/cover_presets_grid.dart';
import 'package:beninconnect/features/media/presentation/controllers/capture_source_picker.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/country_city_fields.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Création d'une communauté.
class CommunityCreatePage extends ConsumerStatefulWidget {
  const CommunityCreatePage({super.key});

  @override
  ConsumerState<CommunityCreatePage> createState() => _CommunityCreatePageState();
}

class _CommunityCreatePageState extends ConsumerState<CommunityCreatePage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  late final _country = TextEditingController(text: ref.read(currentUserProvider)?.country ?? '');
  late final _city = TextEditingController(text: ref.read(currentUserProvider)?.city ?? '');

  CommunityCreateController get _controller => ref.read(communityCreateControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _description, _country, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _importCover() async {
    final source = await CaptureSourcePicker.show(context, title: 'Image de couverture');
    if (source == null) return;
    final error = await _controller.importCover(source);
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  Future<void> _submit() async {
    final community = await _controller.submit(
      name: _name.text,
      description: _description.text,
      country: _country.text,
      city: _city.text,
    );
    if (community == null || !mounted) return;
    AppToast.show('Communauté « ${community.name} » créée.', kind: ToastKind.success);
    context.pushReplacement(AppRoutes.community(community.id));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityCreateControllerProvider);
    final categories = ref.watch(communitiesControllerProvider.select((s) => s.categories));

    return Scaffold(
      body: ScreenBackground(
        child: FormScrollView(
          header: const ScreenHeader(title: 'Créer une communauté'),
          children: [
            FormErrorBanner(message: state.formError),
            AppTextField(
              controller: _name,
              label: 'Nom de la communauté',
              placeholder: 'Béninois de Bordeaux',
              error: state.errorOf(CommunityFormField.name),
              maxLength: CommunityFormValidator.maxName,
              textCapitalization: TextCapitalization.sentences,
            ),
            AppTextField(
              controller: _description,
              label: 'Description',
              placeholder: "Présentez l'objectif de la communauté…",
              error: state.errorOf(CommunityFormField.description),
              hint: '${_description.text.length} / ${CommunityFormValidator.maxDescription}',
              minLines: 3,
              maxLines: 6,
              maxLength: CommunityFormValidator.maxDescription,
              textCapitalization: TextCapitalization.sentences,
            ),
            SelectField<String?>(
              label: 'Catégorie',
              value: state.category,
              error: state.errorOf(CommunityFormField.category),
              options: [for (final c in categories) SelectOption(value: c, label: c)],
              onChanged: (value) => value == null ? null : _controller.setCategory(value),
            ),
            CountryCityFields(
              countryController: _country,
              cityController: _city,
              countryError: state.errorOf(CommunityFormField.country),
              cityError: state.errorOf(CommunityFormField.city),
            ),
            CommunityVisibilitySelector(value: state.visibility, onChanged: _controller.setVisibility),
            CommunityCoverPicker(cover: state.cover, isUploading: state.isUploadingCover, onImport: _importCover),
            CoverPresetsGrid(paths: CoverPresets.paths, selected: state.cover, onSelected: _controller.choosePreset),
            const SizedBox(height: 20),
            AppButton(
              label: 'Créer la communauté',
              loading: state.isSubmitting,
              onPressed: state.isUploadingCover ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
