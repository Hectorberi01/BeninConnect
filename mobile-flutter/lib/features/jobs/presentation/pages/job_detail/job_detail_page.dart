import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_providers.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_report_flow.dart';
import 'package:beninconnect/features/jobs/presentation/pages/job_detail/widgets/job_source_notice.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/company_logo.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/info_line.dart';
import 'package:beninconnect/shared/widgets/job_favorite_button.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Détail d'une offre : informations, description, postuler sur la source, signaler.
class JobDetailPage extends ConsumerWidget {
  const JobDetailPage({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobOfferProvider(jobId));
    return Scaffold(
      body: ScreenBackground(
        child: switch (job) {
          AsyncData(:final value) => _JobDetails(job: value),
          AsyncError(:final error) => Column(
              children: [
                const ScreenHeader(title: 'Offre d’emploi'),
                Expanded(
                  child: Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(jobOfferProvider(jobId)),
                    ),
                  ),
                ),
              ],
            ),
          _ => const Column(children: [ScreenHeader(title: 'Offre d’emploi'), Expanded(child: LoadingView())]),
        },
      ),
    );
  }
}

class _JobDetails extends ConsumerStatefulWidget {
  const _JobDetails({required this.job});

  final JobOffer job;

  @override
  ConsumerState<_JobDetails> createState() => _JobDetailsState();
}

class _JobDetailsState extends ConsumerState<_JobDetails> {
  late var _reported = widget.job.reportedByMe;

  Future<void> _report() async {
    if (await JobReportFlow.open(context, ref, widget.job.id) && mounted) setState(() => _reported = true);
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final colors = context.colors;
    final closing = job.closingAt;
    return Column(
      children: [
        ScreenHeader(
          title: 'Offre d’emploi',
          actions: [
            JobFavoriteButton(job: job),
            if (!_reported)
              IconButton(tooltip: 'Signaler cette offre', icon: const Icon(Icons.flag_outlined), onPressed: _report),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CompanyLogo(logoUrl: job.companyLogoUrl, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (job.companyName case final company?)
                          Text(company, style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text)),
                        MutedText('Publiée ${DateFormatter.relative(job.publishedAt).toLowerCase()}'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(job.title, style: AppTextStyles.h1.copyWith(color: colors.text)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AppTag(label: JobTexts.contract(job)),
                  if (job.isRemote) const AppTag(label: 'Télétravail', tone: AppTagTone.neutral),
                  if (job.isExpired) const AppTag(label: 'Offre expirée', tone: AppTagTone.warning),
                ],
              ),
              const SizedBox(height: 12),
              if (JobTexts.location(job).isNotEmpty) InfoLine(icon: Icons.place_outlined, title: JobTexts.location(job)),
              if (job.workingTime case final time?) InfoLine(icon: Icons.schedule, title: time),
              if (job.salaryLabel case final salary?) InfoLine(icon: Icons.payments_outlined, title: salary),
              if (job.sectorLabel case final sector?) InfoLine(icon: Icons.domain, title: sector),
              if (closing != null)
                InfoLine(icon: Icons.event_busy_outlined, title: 'Candidatures jusqu’au ${DateFormatter.longDate(closing)}'),
              const SizedBox(height: 18),
              Text('Description', style: AppTextStyles.h3.copyWith(color: colors.text)),
              const SizedBox(height: 6),
              Text(
                job.description.isEmpty ? 'Consultez le détail de l’offre sur le site de la source.' : job.description,
                style: AppTextStyles.body.copyWith(color: colors.text),
              ),
              JobSourceNotice(sourceLabel: job.sourceLabel),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.border, width: 0.5)),
          ),
          child: AppButton(
            label: job.isExpired ? 'Offre expirée' : 'Postuler sur ${JobTexts.sourceName(job)}',
            icon: Icons.open_in_new,
            onPressed: job.isExpired || job.applyUrl.isEmpty ? null : () => ExternalLinks.open(job.applyUrl),
          ),
        ),
      ],
    );
  }
}
