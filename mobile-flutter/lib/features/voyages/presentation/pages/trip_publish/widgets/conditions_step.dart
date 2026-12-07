import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_form_rules.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_checkbox.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/parcel_category_chips.dart';
import 'package:beninconnect/shared/widgets/prohibited_notice.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Étape 2 : colis acceptés, prix indicatif, zones de remise, informations, règles.
class ConditionsStep extends StatelessWidget {
  const ConditionsStep({
    super.key,
    required this.price,
    required this.zones,
    required this.notes,
    required this.categories,
    required this.currency,
    required this.rulesAccepted,
    required this.info,
    required this.onCategories,
    required this.onCurrency,
    required this.onRules,
  });

  final TextEditingController price;
  final TextEditingController zones;
  final TextEditingController notes;
  final List<ParcelCategory> categories;
  final TripCurrency currency;
  final bool rulesAccepted;
  final VoyagesInfo? info;
  final ValueChanged<List<ParcelCategory>> onCategories;
  final ValueChanged<TripCurrency> onCurrency;
  final ValueChanged<bool> onRules;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final details = info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Vos conditions', style: AppTextStyles.h3.copyWith(color: colors.text)),
        const SizedBox(height: 12),
        Text('Colis acceptés', style: AppTextStyles.label.copyWith(color: colors.text)),
        const SizedBox(height: 8),
        ParcelCategoryChips(selected: categories, onChanged: onCategories),
        const SizedBox(height: 16),
        AppTextField(
          controller: price,
          label: 'Prix indicatif au kilo (facultatif)',
          placeholder: currency == TripCurrency.eur ? 'Ex. 10' : 'Ex. 5000',
          error: TripFormRules.priceError(price.text),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
        ),
        SegmentedControl<TripCurrency>(
          value: currency,
          options: [for (final c in TripCurrency.values) SelectOption(value: c, label: c.label)],
          onChanged: onCurrency,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: zones,
          label: 'Zones de remise (facultatif)',
          placeholder: 'Ex. Paris 11e, Gare du Nord',
          maxLength: TripFormRules.maxZones,
        ),
        AppTextField(
          controller: notes,
          label: 'Informations (facultatif)',
          placeholder: 'Ex. valise en soute, remise la veille au soir',
          minLines: 3,
          maxLines: 6,
          maxLength: TripFormRules.maxNotes,
          textCapitalization: TextCapitalization.sentences,
        ),
        if (details != null) ...[
          ProhibitedNotice(items: details.prohibitedItems),
          NoticeBox(
            icon: Icons.gpp_maybe_outlined,
            text: '${details.travelerAdvice.join(' ')} ${details.travelerResponsibility}',
          ),
        ],
        const SizedBox(height: 12),
        AppCheckbox(
          checked: rulesAccepted,
          onChanged: onRules,
          label: 'J’ai lu ces règles : je vérifierai chaque colis et je refuserai en cas de doute.',
        ),
      ],
    );
  }
}
