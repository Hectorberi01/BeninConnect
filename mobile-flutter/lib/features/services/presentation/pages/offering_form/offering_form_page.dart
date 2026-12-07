import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/rules/offering_form_rules.dart';
import 'package:beninconnect/features/services/domain/rules/service_price.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/offering_form/logic/leaf_categories.dart';
import 'package:beninconnect/features/services/presentation/pages/offering_form/logic/offering_form_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/offering_form/widgets/offering_photos_grid.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:beninconnect/shared/widgets/switch_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Création ou modification d'une offre (8 photos au plus).
class OfferingFormPage extends ConsumerWidget {
  const OfferingFormPage({super.key, this.offeringId, this.first = false});

  final String? offeringId;

  /// Première offre après la création du profil.
  final bool first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myProviderControllerProvider);
    final tree = ref.watch(serviceCategoriesProvider);
    final provider = mine.value;
    final Widget body;
    if (!mine.hasValue || !tree.hasValue) {
      body = const Column(children: [ScreenHeader(title: 'Offre'), Expanded(child: LoadingView())]);
    } else if (provider == null) {
      body = const Column(
        children: [
          ScreenHeader(title: 'Offre'),
          Padding(padding: EdgeInsets.all(16), child: MutedText('Créez d’abord votre profil prestataire.')),
        ],
      );
    } else {
      body = _OfferingForm(
        provider: provider,
        existing: provider.offerings.where((o) => o.id == offeringId).firstOrNull,
        tree: tree.value!,
        first: first,
      );
    }
    return Scaffold(body: ScreenBackground(child: body));
  }
}

class _OfferingForm extends ConsumerStatefulWidget {
  const _OfferingForm({required this.provider, required this.existing, required this.tree, required this.first});

  final MyProvider provider;
  final ServiceOffering? existing;
  final List<ServiceCategory> tree;
  final bool first;

  @override
  ConsumerState<_OfferingForm> createState() => _OfferingFormState();
}

class _OfferingFormState extends ConsumerState<_OfferingForm> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _description = TextEditingController(text: widget.existing?.description ?? '');
  late final _price = TextEditingController(text: _amountText(widget.existing?.priceAmount));
  late final _duration = TextEditingController(text: widget.existing?.durationMinutes?.toString() ?? '');

  static String _amountText(double? amount) =>
      amount == null ? '' : (amount == amount.roundToDouble() ? amount.toInt().toString() : '$amount'.replaceAll('.', ','));

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _duration]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final controller = ref.read(offeringFormControllerProvider(widget.existing?.id).notifier);
    final outcome = await controller.save(
      title: _title.text,
      description: _description.text,
      amount: ServicePrice.parse(_price.text),
      durationMinutes: int.tryParse(_duration.text),
    );
    if (!showOutcome(outcome) || !mounted) return;
    // Première offre d'un profil en brouillon : proposer l'envoi en vérification.
    if (widget.first && widget.provider.status == ProviderStatus.draft) {
      final send = await ConfirmDialog.show(
        context,
        title: 'Envoyer votre profil en vérification ?',
        message: 'Notre équipe le vérifie avant sa mise en ligne. Vous pourrez encore le modifier.',
        confirmLabel: 'Envoyer',
      );
      if (send) showOutcome(await ref.read(myProviderControllerProvider.notifier).submit());
    }
    if (mounted) context.pushReplacement(AppRoutes.providerSpace);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = offeringFormControllerProvider(widget.existing?.id);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final info = ref.watch(servicesInfoProvider).value;
    final category = LeafCategories.of(widget.tree).where((c) => c.id == state.categoryId).firstOrNull;
    final labelStyle = AppTextStyles.label.copyWith(color: colors.text);

    return Column(
      children: [
        ScreenHeader(
          title: widget.existing != null ? 'Modifier l’offre' : (widget.first ? 'Votre première offre' : 'Nouvelle offre'),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([_title, _price]),
            builder: (context, _) {
              final valid = OfferingFormRules.isValid(
                categoryId: state.categoryId,
                title: _title.text,
                priceType: state.priceType,
                amount: ServicePrice.parse(_price.text),
              );
              return ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
                children: [
                  SelectField<String?>(
                    label: 'Catégorie',
                    placeholder: 'Choisir une catégorie',
                    value: state.categoryId,
                    options: LeafCategories.options(widget.tree),
                    onChanged: controller.setCategory,
                  ),
                  if ((category?.requiresQualification ?? false) && info != null)
                    NoticeBox(
                      icon: Icons.gpp_maybe_outlined,
                      text: 'Métier réglementé : cochez la déclaration sur l’honneur dans votre profil. '
                          '${info.qualifications}',
                    ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _title,
                    label: 'Titre',
                    placeholder: 'Ex. : Tresses africaines à domicile',
                    maxLength: OfferingFormRules.maxTitle,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  AppTextField(
                    controller: _description,
                    label: 'Description',
                    placeholder: 'Ce qui est compris, le matériel, les délais…',
                    minLines: 4,
                    maxLines: 10,
                    maxLength: OfferingFormRules.maxDescription,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  Text('Prix', style: labelStyle),
                  const SizedBox(height: 6),
                  SegmentedControl<PriceType>(
                    value: state.priceType,
                    options: [for (final t in PriceType.values) SelectOption(value: t, label: t.label)],
                    onChanged: controller.setPriceType,
                  ),
                  const SizedBox(height: 12),
                  if (state.priceType != PriceType.quote)
                    AppTextField(
                      controller: _price,
                      label: 'Montant (${ServicePrice.unit(widget.provider.currency)})',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                    ),
                  AppTextField(
                    controller: _duration,
                    label: 'Durée habituelle en minutes (facultatif)',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  Text(
                    'Photos de vos réalisations (${state.images.length}/${OfferingFormRules.maxImages})',
                    style: labelStyle,
                  ),
                  const SizedBox(height: 6),
                  OfferingPhotosGrid(
                    images: state.images,
                    uploading: state.uploading,
                    preparing: state.preparing,
                    onAdd: controller.addPhotos,
                    onRemove: controller.removeImage,
                  ),
                  const SizedBox(height: 6),
                  const MutedText(
                    '5 Mo au plus par photo, localisation retirée automatiquement. Les photos stockées sur iCloud '
                    'sont d’abord téléchargées : patientez quelques secondes.',
                  ),
                  if (widget.existing != null)
                    SwitchRow(
                      icon: Icons.visibility_outlined,
                      label: 'Offre visible',
                      description: 'Désactivez-la pour la mettre en pause.',
                      value: state.active,
                      onChanged: controller.setActive,
                    ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Enregistrer l’offre',
                    icon: Icons.check,
                    loading: state.saving,
                    onPressed: valid && !state.busy ? _save : null,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
