import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/company_logo.dart';
import 'package:beninconnect/shared/widgets/job_favorite_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Carte d'une offre d'emploi : entreprise, lieu, contrat, source, favori.
class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});

  final JobOfferSummary job;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: () => context.push(AppRoutes.job(job.id)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompanyLogo(logoUrl: job.companyLogoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 16, color: colors.text),
                    ),
                    if (job.companyName case final company?)
                      Text(company, maxLines: 1, style: AppTextStyles.body.copyWith(color: colors.text)),
                    MutedText(JobTexts.location(job), maxLines: 1),
                  ],
                ),
              ),
              JobFavoriteButton(job: job),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              AppTag(label: JobTexts.contract(job)),
              if (job.isRemote) const AppTag(label: 'Télétravail', tone: AppTagTone.neutral),
              if (job.isExpired) const AppTag(label: 'Expirée', tone: AppTagTone.warning),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border, width: 0.5))),
            child: Row(
              children: [
                Expanded(child: MutedText(job.sourceLabel, maxLines: 1)),
                MutedText(DateFormatter.relative(job.publishedAt)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
