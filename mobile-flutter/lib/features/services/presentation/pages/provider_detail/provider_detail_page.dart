import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/entities/service_report_target.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_report_flow.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/logic/provider_location_text.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/logic/provider_reviews_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/offering_card.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/provider_action_bar.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/provider_hero.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/review_item.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/info_line.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/provider_favorite_button.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Fiche publique d'un prestataire : offres, avis vérifiés, contact.
class ProviderDetailPage extends ConsumerWidget {
  const ProviderDetailPage({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(providerDetailProvider(providerId));
    return Scaffold(
      body: ScreenBackground(
        child: switch (detail) {
          AsyncData(:final value) => _ProviderDetails(provider: value),
          AsyncError(:final error) => Column(
              children: [
                const ScreenHeader(title: 'Prestataire'),
                Expanded(
                  child: Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(providerDetailProvider(providerId)),
                    ),
                  ),
                ),
              ],
            ),
          _ => const Column(children: [ScreenHeader(title: 'Prestataire'), Expanded(child: LoadingView())]),
        },
      ),
    );
  }
}

class _ProviderDetails extends ConsumerWidget {
  const _ProviderDetails({required this.provider});

  final ProviderDetail provider;

  void _quote(BuildContext context, ServiceOffering offering) => context.push(
        AppRoutes.serviceQuote(offeringId: offering.id, title: offering.title, provider: provider.displayName),
      );

  void _report(BuildContext context, WidgetRef ref, ServiceReportTarget target, String id) =>
      ServiceReportFlow.open(context, ref, target: target, id: id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final p = provider;
    final info = ref.watch(servicesInfoProvider).value;
    final reviews = ref.watch(providerReviewsControllerProvider(p.id));
    final reviewsController = ref.read(providerReviewsControllerProvider(p.id).notifier);
    final first = p.offerings.firstOrNull;
    final phone = p.phone;

    return Column(
      children: [
        ScreenHeader(
          title: 'Prestataire',
          actions: [
            ProviderFavoriteButton(providerId: p.id, initial: p.isFavorite),
            if (!p.isMine)
              IconButton(
                tooltip: 'Signaler ce profil',
                icon: const Icon(Icons.flag_outlined),
                onPressed: () => _report(context, ref, ServiceReportTarget.profile, p.id),
              ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(providerDetailProvider(p.id).future),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ProviderHero(provider: p),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoLine(icon: Icons.place_outlined, title: ProviderLocationText.of(p)),
                      if (ServiceTexts.responseTime(p.medianResponseMinutes) case final response?)
                        InfoLine(icon: Icons.quickreply_outlined, title: response),
                      if (phone != null) InfoLine(icon: Icons.phone_outlined, title: phone),
                      if (p.memberSince case final since?)
                        InfoLine(
                          icon: Icons.event_available_outlined,
                          title: 'Sur BéninConnect depuis ${DateFormatter.monthYear(since)}',
                        ),
                      if (p.bio case final bio?) ...[
                        const SizedBox(height: 10),
                        Text(bio, style: AppTextStyles.body.copyWith(color: colors.text)),
                      ],
                      if (p.hasRegulatedServices && info != null)
                        NoticeBox(icon: Icons.gpp_maybe_outlined, text: info.qualifications),
                    ],
                  ),
                ),
                const SectionTitle(title: 'Services proposés'),
                for (final o in p.offerings)
                  OfferingCard(
                    key: ValueKey(o.id),
                    offering: o,
                    onQuote: p.isMine ? null : () => _quote(context, o),
                    onReport: p.isMine ? null : () => _report(context, ref, ServiceReportTarget.offering, o.id),
                  ),
                SectionTitle(title: 'Avis vérifiés (${reviews.total})'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (info != null) MutedText(info.reviews),
                      if (reviews.items.isEmpty)
                        const Padding(padding: EdgeInsets.only(top: 8), child: MutedText('Pas encore d’avis.')),
                      for (final r in reviews.items)
                        ReviewItem(
                          key: ValueKey(r.id),
                          review: r,
                          canReply: p.isMine && r.providerReply == null,
                          onReply: (text) async => showOutcome(await reviewsController.reply(r, text)),
                          onReport: () => _report(context, ref, ServiceReportTarget.review, r.id),
                        ),
                      if (reviews.nextCursor != null) ...[
                        const SizedBox(height: 8),
                        AppButton(
                          label: 'Voir plus d’avis',
                          kind: AppButtonKind.secondary,
                          small: true,
                          loading: reviews.isLoadingMore,
                          onPressed: reviewsController.loadMore,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ProviderActionBar(
          isMine: p.isMine,
          onManage: () => context.push(AppRoutes.providerSpace),
          onCall: phone == null ? null : () => ExternalLinks.call(phone),
          onQuote: first == null ? null : () => _quote(context, first),
        ),
      ],
    );
  }
}
