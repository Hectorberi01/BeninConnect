import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:flutter/material.dart';

/// Pays et contrat (avec le nombre d'offres), puis Télétravail.
class JobFiltersRow extends StatelessWidget {
  const JobFiltersRow({
    super.key,
    required this.facets,
    required this.filter,
    required this.onCountry,
    required this.onContract,
    required this.onRemote,
  });

  final JobFacets facets;
  final JobFilter filter;
  final ValueChanged<String?> onCountry;
  final ValueChanged<JobContract?> onContract;
  final VoidCallback onRemote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remote = filter.remoteOnly;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SelectField<String?>(
                  label: 'Pays',
                  value: filter.country,
                  options: [
                    const SelectOption(value: null, label: 'Tous les pays'),
                    for (final c in facets.countries)
                      SelectOption(value: c.label, label: '${JobTexts.countryName(c.label)} (${c.count})'),
                  ],
                  onChanged: onCountry,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SelectField<JobContract?>(
                  label: 'Contrat',
                  value: filter.contract,
                  options: [
                    const SelectOption(value: null, label: 'Tous les contrats'),
                    for (final c in facets.contracts)
                      if (JobContract.tryParse(c.label) case final contract?)
                        SelectOption(value: contract, label: '${contract.label} (${c.count})'),
                  ],
                  onChanged: onContract,
                ),
              ),
            ],
          ),
          Semantics(
            button: true,
            selected: remote,
            child: GestureDetector(
              onTap: onRemote,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: remote ? colors.primary : colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: remote ? colors.primary : colors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.home_work_outlined, size: 18, color: remote ? colors.onPrimary : colors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'Télétravail',
                      style: AppTextStyles.label.copyWith(color: remote ? colors.onPrimary : colors.text),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
