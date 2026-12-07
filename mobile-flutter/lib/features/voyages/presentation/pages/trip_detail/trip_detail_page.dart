import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_report_target.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_report_flow.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_detail/widgets/traveler_card.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_detail/widgets/traveler_reviews.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_detail/widgets/trip_summary_card.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/booking_status_tag.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/prohibited_notice.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Détail d'un trajet : conditions, voyageur, ma réservation, réserver.
class TripDetailPage extends ConsumerWidget {
  const TripDetailPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider(tripId));
    final mine = trip.value?.trip.isMine ?? true;
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              ScreenHeader(
                title: 'Trajet',
                actions: [
                  if (!mine)
                    IconButton(
                      tooltip: 'Signaler ce trajet',
                      icon: const Icon(Icons.flag_outlined),
                      onPressed: () => VoyageReportFlow.open(context, ref, target: VoyageReportTarget.trip, id: tripId),
                    ),
                ],
              ),
              Expanded(
                child: switch (trip) {
                  AsyncData(:final value) => _TripDetails(detail: value),
                  AsyncError(:final error) => Center(
                      child: ErrorStateView(
                        message: AppException.messageOf(error),
                        onRetry: () => ref.invalidate(tripProvider(tripId)),
                      ),
                    ),
                  _ => const LoadingView(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripDetails extends ConsumerWidget {
  const _TripDetails({required this.detail});

  final TripDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = detail.trip;
    final info = ref.watch(voyagesInfoProvider).value;
    final reviews = ref.watch(voyageReviewsProvider(t.traveler.id)).value;
    final travelerReviews = (reviews?.items ?? const []).where((r) => r.aboutTraveler).take(5).toList();
    final booking = detail.myBooking;

    return RefreshIndicator(
      onRefresh: () => ref.refresh(tripProvider(t.id).future),
      child: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 40),
        children: [
          TripSummaryCard(detail: detail),
          TravelerCard(detail: detail),
          if (booking != null)
            AppCard(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ma réservation : ${VoyageTexts.kg(booking.weightKg)}',
                          style: AppTextStyles.label.copyWith(color: context.colors.text),
                        ),
                      ),
                      BookingStatusTag(status: booking.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextLink(label: 'Voir mes envois', onTap: () => context.push(AppRoutes.voyagesMine(sent: true))),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (t.isMine)
                  AppButton(
                    label: 'Gérer mon trajet',
                    icon: Icons.settings_outlined,
                    onPressed: () => context.push(AppRoutes.voyagesMine()),
                  )
                else if (detail.canBook)
                  AppButton(
                    label: 'Réserver des kilos',
                    icon: Icons.luggage_outlined,
                    onPressed: () => context.push(AppRoutes.tripBook(t.id)),
                  ),
                if (info != null) ...[
                  ProhibitedNotice(items: info.prohibitedItems),
                  NoticeBox(icon: Icons.handshake_outlined, text: info.intermediation),
                  for (final link in info.customsLinks)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextLink(label: link.label, onTap: () => ExternalLinks.open(link.url)),
                    ),
                ],
              ],
            ),
          ),
          TravelerReviews(reviews: travelerReviews),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: MutedText('Publié ${DateFormatter.relative(detail.createdAt).toLowerCase()}'),
          ),
        ],
      ),
    );
  }
}
