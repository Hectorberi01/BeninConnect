import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/events/data/presets/event_image_presets.dart';
import 'package:beninconnect/features/events/domain/rules/event_form_rules.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_providers.dart';
import 'package:beninconnect/features/events/presentation/pages/event_create/logic/event_create_controller.dart';
import 'package:beninconnect/features/events/presentation/pages/event_create/logic/my_communities_provider.dart';
import 'package:beninconnect/features/events/presentation/pages/event_create/widgets/event_schedule_picker.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/country_city_fields.dart';
import 'package:beninconnect/shared/widgets/cover_presets_grid.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Création d'un événement.
class EventCreatePage extends ConsumerStatefulWidget {
  const EventCreatePage({super.key, this.communityId});

  final String? communityId;

  @override
  ConsumerState<EventCreatePage> createState() => _EventCreatePageState();
}

class _EventCreatePageState extends ConsumerState<EventCreatePage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _duration = TextEditingController(text: '2');
  final _capacity = TextEditingController();
  late final _city = TextEditingController(text: ref.read(currentUserProvider)?.city ?? '');
  late final _country = TextEditingController(text: ref.read(currentUserProvider)?.country ?? '');

  EventCreateController get _controller => ref.read(eventCreateControllerProvider(widget.communityId).notifier);

  @override
  void initState() {
    super.initState();
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _address, _duration, _capacity, _city, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final event = await _controller.submit(
      title: _title.text,
      description: _description.text,
      city: _city.text,
      country: _country.text,
      address: _address.text,
      duration: _duration.text,
      capacity: _capacity.text,
    );
    if (event == null || !mounted) return;
    AppToast.show('Événement « ${event.title} » publié.', kind: ToastKind.success);
    context.pushReplacement(AppRoutes.event(event.id));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventCreateControllerProvider(widget.communityId));
    final categories = ref.watch(eventCategoriesProvider).value ?? const [];
    final communities = ref.watch(myCommunitiesProvider).value ?? const <Community>[];

    return Scaffold(
      body: ScreenBackground(
        child: FormScrollView(
          header: const ScreenHeader(title: 'Créer un événement'),
          children: [
            FormErrorBanner(message: state.formError),
            AppTextField(
              controller: _title,
              label: 'Titre',
              placeholder: 'Afterwork de la diaspora',
              error: state.errorOf(EventFormField.title),
              maxLength: EventFormRules.maxTitle,
              textCapitalization: TextCapitalization.sentences,
            ),
            AppTextField(
              controller: _description,
              label: 'Description',
              placeholder: 'Programme, public, informations pratiques…',
              error: state.errorOf(EventFormField.description),
              hint: '${_description.text.length} / ${EventFormRules.maxDescription}',
              minLines: 3,
              maxLines: 6,
              maxLength: EventFormRules.maxDescription,
              textCapitalization: TextCapitalization.sentences,
            ),
            SelectField<String?>(
              label: 'Catégorie',
              value: state.category,
              error: state.errorOf(EventFormField.category),
              options: [for (final c in categories) SelectOption(value: c, label: c)],
              onChanged: (value) => value == null ? null : _controller.setCategory(value),
            ),
            CountryCityFields(
              countryController: _country,
              cityController: _city,
              cityError: state.errorOf(EventFormField.city),
            ),
            AppTextField(
              controller: _address,
              label: 'Adresse',
              placeholder: '12 rue de la République',
              error: state.errorOf(EventFormField.address),
            ),
            EventSchedulePicker(
              startsAt: state.startsAt,
              error: state.errorOf(EventFormField.date),
              onDate: _controller.setDate,
              onTime: _controller.setTime,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _duration,
                    label: 'Durée (heures)',
                    error: state.errorOf(EventFormField.duration),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _capacity,
                    label: 'Capacité',
                    placeholder: 'Illimitée',
                    error: state.errorOf(EventFormField.capacity),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            SelectField<String?>(
              label: 'Communauté organisatrice',
              value: state.communityId,
              options: [
                const SelectOption(value: null, label: 'Aucune'),
                for (final c in communities) SelectOption(value: c.id, label: c.name),
              ],
              onChanged: _controller.setCommunity,
            ),
            CoverPresetsGrid(
              paths: EventImagePresets.paths,
              selected: state.image,
              onSelected: _controller.setImage,
            ),
            const SizedBox(height: 20),
            AppButton(label: "Publier l'événement", loading: state.isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
