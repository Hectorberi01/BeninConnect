import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/company_logo.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Vignette d'une offre (rangée horizontale de l'accueil).
class JobTile extends StatelessWidget {
  const JobTile({super.key, required this.job});

  final JobOfferSummary job;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: AppCard(
        onTap: () => context.push(AppRoutes.job(job.id)),
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CompanyLogo(logoUrl: job.companyLogoUrl, size: 36),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: Text(
                job.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(color: context.colors.text),
              ),
            ),
            MutedText(job.companyName ?? JobTexts.location(job), maxLines: 1),
            const SizedBox(height: 8),
            AppTag(label: JobTexts.contract(job)),
          ],
        ),
      ),
    );
  }
}
