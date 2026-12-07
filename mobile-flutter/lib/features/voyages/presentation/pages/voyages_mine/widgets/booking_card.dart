import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/logic/booking_actions_flow.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/booking_status_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/voyage_person_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Réservation : autre membre, colis, statut, actions selon le rôle et l'état. nested : dans un trajet.
class BookingCard extends ConsumerWidget {
  const BookingCard({super.key, required this.booking, this.nested = false});

  final Booking booking;
  final bool nested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final b = booking;
    final other = b.other;
    final accepted = b.status == BookingStatus.accepted;
    final sender = !b.iAmTraveler;
    final conversationId = b.conversationId;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            VoyagePersonAvatar(person: other, size: nested ? 32 : 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.iAmTraveler ? '${other.name} · ${VoyageTexts.kg(b.weightKg)}' : '${b.fromCity} → ${b.toCity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(color: colors.text),
                  ),
                  MutedText(
                    b.iAmTraveler
                        ? '${b.category.label} · ${DateFormatter.relative(b.createdAt)}'
                        : '${TripDay.format(b.departureDate)} · ${other.name} · ${VoyageTexts.kg(b.weightKg)}',
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            BookingStatusTag(status: b.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(b.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTextStyles.body.copyWith(color: colors.text)),
        if (b.declineReason case final reason?) MutedText('Motif : $reason'),
        if (b.disputeReason case final reason?) MutedText('Litige : $reason'),
        if (b.resolutionNote case final note?) MutedText('Décision : $note'),
        if (sender && accepted)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: MutedText(
              b.codeLocked
                  ? 'Code bloqué après trop d’essais : générez-en un nouveau.'
                  : b.hasCode
                      ? 'Code de remise transmis.'
                      : 'Générez le code et envoyez-le à votre destinataire.',
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (conversationId != null)
              AppButton(
                label: 'Conversation',
                kind: AppButtonKind.secondary,
                small: true,
                icon: Icons.chat_bubble_outline,
                onPressed: () => context.push(AppRoutes.conversation(conversationId)),
              ),
            if (b.iAmTraveler && b.status == BookingStatus.pending) ...[
              AppButton(label: 'Accepter', small: true, icon: Icons.check, onPressed: () => BookingActionsFlow.accept(ref, b)),
              AppButton(
                label: 'Refuser',
                kind: AppButtonKind.secondary,
                small: true,
                onPressed: () => BookingActionsFlow.decline(context, ref, b),
              ),
            ],
            if (b.iAmTraveler && accepted)
              AppButton(
                label: 'Confirmer la livraison',
                small: true,
                icon: Icons.inventory_outlined,
                onPressed: () => context.push(AppRoutes.deliver(bookingId: b.id, name: b.sender.name)),
              ),
            if (sender && accepted)
              AppButton(
                label: b.hasCode || b.codeLocked ? 'Nouveau code' : 'Obtenir le code',
                small: true,
                icon: Icons.key_outlined,
                onPressed: () => BookingActionsFlow.issueCode(context, ref, b),
              ),
            if (b.isOpen)
              AppButton(
                label: 'Annuler',
                kind: AppButtonKind.secondary,
                small: true,
                onPressed: () => BookingActionsFlow.cancel(context, ref, b),
              ),
            if (accepted || b.status == BookingStatus.delivered)
              AppButton(
                label: 'Signaler un problème',
                kind: AppButtonKind.secondary,
                small: true,
                icon: Icons.report_problem_outlined,
                onPressed: () => BookingActionsFlow.dispute(context, ref, b),
              ),
            if (b.canReview)
              AppButton(
                label: 'Laisser un avis',
                small: true,
                icon: Icons.star_outline,
                onPressed: () => context.push(AppRoutes.voyageReview(bookingId: b.id, name: other.name)),
              ),
          ],
        ),
      ],
    );

    if (nested) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.only(top: 12),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border, width: 0.5))),
        child: content,
      );
    }
    return AppCard(margin: const EdgeInsets.fromLTRB(16, 0, 16, 12), padding: const EdgeInsets.all(14), child: content);
  }
}
